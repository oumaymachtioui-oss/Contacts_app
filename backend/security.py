import os
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt

JWT_SECRET = os.getenv('JWT_SECRET')
JWT_ALGORITHM = 'HS256'


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return bcrypt.checkpw(password.encode('utf-8'), password_hash.encode('utf-8'))
    except ValueError:
        return False


def create_access_token(user_id: int) -> str:
    if not JWT_SECRET:
        raise RuntimeError('Définissez la variable d’environnement JWT_SECRET.')
    expires_at = datetime.now(timezone.utc) + timedelta(hours=1)
    return jwt.encode(
        {'sub': str(user_id), 'exp': expires_at},
        JWT_SECRET,
        algorithm=JWT_ALGORITHM,
    )


def decode_access_token(token: str) -> int | None:
    if not JWT_SECRET:
        return None
    try:
        subject = jwt.decode(
            token,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM],
        ).get('sub')
    except jwt.PyJWTError:
        return None
    if not isinstance(subject, str) or not subject.isdecimal():
        return None
    return int(subject)
