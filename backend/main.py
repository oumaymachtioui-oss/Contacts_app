from contextlib import asynccontextmanager
from datetime import datetime, timezone
from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from .database import Base, engine, get_db, migrate_sqlite_schema
from .models import (
    ForgotPasswordRequest,  # CORRIGÉ : nouveau modèle (email seulement)
    LoginRequest,
    Person,
    PersonInput,
    PersonResponse,
    SignupRequest,
    User,
)
from .security import (
    JWT_SECRET,
    create_access_token,
    decode_access_token,
    hash_password,
    verify_password,
)

bearer_scheme = HTTPBearer(auto_error=False)


def _as_utc(value: datetime) -> datetime:
    if value.tzinfo is None:
        return value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc)


@asynccontextmanager
async def lifespan(app: FastAPI):
    if not JWT_SECRET:
        raise RuntimeError('Définissez la variable d’environnement JWT_SECRET.')
    Base.metadata.create_all(bind=engine)
    migrate_sqlite_schema()
    yield


app = FastAPI(title='Mon Répertoire API', lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_methods=['*'],
    allow_headers=['*'],
)


def current_user(
    credentials: Annotated[
        HTTPAuthorizationCredentials | None,
        Depends(bearer_scheme),
    ],
    db: Annotated[Session, Depends(get_db)],
) -> User:
    user_id = (
        decode_access_token(credentials.credentials)
        if credentials is not None
        else None
    )
    user = db.get(User, user_id) if user_id is not None else None
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Jeton absent, invalide ou expiré.',
            headers={'WWW-Authenticate': 'Bearer'},
        )
    return user


@app.post('/inscription', status_code=status.HTTP_201_CREATED)
def register(payload: SignupRequest, db: Annotated[Session, Depends(get_db)]):
    existing_user = db.scalar(select(User).where(User.email == payload.email))
    if existing_user is not None:
        raise HTTPException(status_code=400, detail='Cette adresse email existe déjà.')

    user = User(
        prenom=payload.prenom,
        nom=payload.nom,
        email=payload.email,
        password_hash=hash_password(payload.password),
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError as error:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail='Cette adresse email existe déjà.',
        ) from error
    db.refresh(user)
    return {'id': user.id, 'email': user.email}


@app.post('/login')
def login(payload: LoginRequest, db: Annotated[Session, Depends(get_db)]):
    user = db.scalar(select(User).where(User.email == payload.email))
    if user is None or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Email ou mot de passe incorrect.',
            headers={'WWW-Authenticate': 'Bearer'},
        )
    return {'token': create_access_token(user.id), 'token_type': 'bearer'}


@app.post('/mot-de-passe-oublie')
def forgot_password(payload: ForgotPasswordRequest):  # CORRIGÉ : plus besoin du mot de passe
    # Réponse neutre: aucune information sur l’existence du compte n’est révélée.
    return {
        'message':
            'Si ce compte existe, les instructions de récupération ont été préparées.'
    }


@app.get('/personnes', response_model=list[PersonResponse])
def list_people(
    db: Annotated[Session, Depends(get_db)],
    user: Annotated[User, Depends(current_user)],
):
    return db.scalars(
        select(Person)
        .where(Person.user_id == user.id)
        .order_by(Person.nom, Person.prenom)
    ).all()


@app.post('/personnes', response_model=PersonResponse)
def create_person(
    payload: PersonInput,
    db: Annotated[Session, Depends(get_db)],
    user: Annotated[User, Depends(current_user)],
):
    duplicate = db.scalar(
        select(Person).where(
            Person.user_id == user.id,
            Person.telephone == payload.telephone,
        )
    )
    if duplicate is not None:
        raise HTTPException(
            status_code=400,
            detail='Ce numéro de téléphone existe déjà.',
        )

    now = datetime.now(timezone.utc)
    person = Person(
        **payload.model_dump(exclude={'created_at', 'updated_at'}),
        user_id=user.id,
        created_at=payload.created_at or now,
        updated_at=payload.updated_at or now,
    )
    db.add(person)
    try:
        db.commit()
    except IntegrityError as error:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail='Ce numéro de téléphone existe déjà.',
        ) from error
    db.refresh(person)
    return person


@app.get('/personnes/{person_id}', response_model=PersonResponse)
def get_person(
    person_id: int,
    db: Annotated[Session, Depends(get_db)],
    user: Annotated[User, Depends(current_user)],
):
    person = db.scalar(
        select(Person).where(
            Person.id == person_id,
            Person.user_id == user.id,
        )
    )
    if person is None:
        raise HTTPException(status_code=404, detail='Personne non trouvée.')
    return person


@app.put('/personnes/{person_id}', response_model=PersonResponse)
def update_person(
    person_id: int,
    payload: PersonInput,
    db: Annotated[Session, Depends(get_db)],
    user: Annotated[User, Depends(current_user)],
):
    person = db.scalar(
        select(Person).where(
            Person.id == person_id,
            Person.user_id == user.id,
        )
    )
    if person is None:
        raise HTTPException(status_code=404, detail='Personne non trouvée.')

    duplicate = db.scalar(
        select(Person).where(
            Person.user_id == user.id,
            Person.telephone == payload.telephone,
            Person.id != person_id,
        )
    )
    if duplicate is not None:
        raise HTTPException(
            status_code=400,
            detail='Ce numéro de téléphone existe déjà.',
        )

    now = datetime.now(timezone.utc)
    client_updated_at = (
        _as_utc(payload.updated_at) if payload.updated_at is not None else now
    )
    if client_updated_at < _as_utc(person.updated_at):
        return person

    for field, value in payload.model_dump(
        exclude={'created_at', 'updated_at'}
    ).items():
        setattr(person, field, value)
    person.updated_at = client_updated_at
    try:
        db.commit()
    except IntegrityError as error:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail='Ce numéro de téléphone existe déjà.',
        ) from error
    db.refresh(person)
    return person


@app.delete('/personnes/{person_id}')
def delete_person(
    person_id: int,
    db: Annotated[Session, Depends(get_db)],
    user: Annotated[User, Depends(current_user)],
):
    person = db.scalar(
        select(Person).where(
            Person.id == person_id,
            Person.user_id == user.id,
        )
    )
    if person is None:
        raise HTTPException(status_code=404, detail='Personne non trouvée.')
    db.delete(person)
    db.commit()
    return {'message': 'Personne supprimée avec succès.'}