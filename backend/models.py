from datetime import datetime, timezone

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column
from pydantic import BaseModel, ConfigDict, field_validator

from .database import Base


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


class User(Base):
    __tablename__ = 'users'

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    prenom: Mapped[str] = mapped_column(String, nullable=False)
    nom: Mapped[str] = mapped_column(String, nullable=False)
    email: Mapped[str] = mapped_column(String, unique=True, index=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String, nullable=False)


class Person(Base):
    __tablename__ = 'persons'
    __table_args__ = (
        UniqueConstraint('user_id', 'telephone', name='uq_person_user_telephone'),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    user_id: Mapped[int] = mapped_column(ForeignKey('users.id'), nullable=False, index=True)
    nom: Mapped[str] = mapped_column(String, index=True, nullable=False)
    prenom: Mapped[str] = mapped_column(String, index=True, nullable=False)
    telephone: Mapped[str] = mapped_column(String, nullable=False)
    email: Mapped[str | None] = mapped_column(String, nullable=True)
    is_favorite: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=False, server_default='0'
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=_utcnow
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=_utcnow
    )


class SignupRequest(BaseModel):
    prenom: str
    nom: str
    email: str
    password: str

    @field_validator('prenom', 'nom')
    @classmethod
    def require_name(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError('Ce champ est obligatoire.')
        return value

    @field_validator('email')
    @classmethod
    def normalize_email(cls, value: str) -> str:
        value = value.strip().lower()
        if '@' not in value or ' ' in value:
            raise ValueError('Adresse email invalide.')
        return value

    @field_validator('password')
    @classmethod
    def validate_password(cls, value: str) -> str:
        if len(value) < 6:
            raise ValueError('Le mot de passe doit contenir au moins 6 caractères.')
        if len(value.encode('utf-8')) > 72:
            raise ValueError('Le mot de passe ne peut pas dépasser 72 octets.')
        return value


class LoginRequest(BaseModel):
    email: str
    password: str

    @field_validator('email')
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class ForgotPasswordRequest(BaseModel):
    email: str

    @field_validator('email')
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class PersonInput(BaseModel):
    nom: str
    prenom: str
    telephone: str
    email: str | None = None
    is_favorite: bool = False
    created_at: datetime | None = None
    updated_at: datetime | None = None

    @field_validator('nom', 'prenom', 'telephone')
    @classmethod
    def require_contact_field(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError('Ce champ est obligatoire.')
        return value

    @field_validator('email', mode='before')
    @classmethod
    def normalize_optional_email(cls, value: str | None) -> str | None:
        if value is None:
            return None
        value = value.strip()
        if not value:
            return None
        if '@' not in value or ' ' in value:
            raise ValueError('Adresse email invalide.')
        return value


class PersonResponse(BaseModel):
    id: int
    nom: str
    prenom: str
    telephone: str
    email: str | None
    is_favorite: bool
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
