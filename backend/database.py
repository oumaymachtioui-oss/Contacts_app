import os
from pathlib import Path

from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, sessionmaker

DATABASE_URL = os.getenv(
    'DATABASE_URL',
    f"sqlite:///{(Path(__file__).parent / 'contacts.db').as_posix()}",
)

engine = create_engine(
    DATABASE_URL,
    connect_args={'check_same_thread': False}
    if DATABASE_URL.startswith('sqlite')
    else {},
)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


class Base(DeclarativeBase):
    pass


def migrate_sqlite_schema() -> None:
    if engine.dialect.name != 'sqlite':
        return

    with engine.begin() as connection:
        columns = {
            row[1] for row in connection.exec_driver_sql('PRAGMA table_info(persons)')
        }
        if not columns:
            return
        if 'is_favorite' not in columns:
            connection.exec_driver_sql(
                "ALTER TABLE persons ADD COLUMN is_favorite BOOLEAN NOT NULL DEFAULT 0"
            )
        if 'created_at' not in columns:
            connection.exec_driver_sql('ALTER TABLE persons ADD COLUMN created_at DATETIME')
        if 'updated_at' not in columns:
            connection.exec_driver_sql('ALTER TABLE persons ADD COLUMN updated_at DATETIME')
        connection.exec_driver_sql(
            'UPDATE persons SET '
            'created_at = COALESCE(created_at, CURRENT_TIMESTAMP), '
            'updated_at = COALESCE(updated_at, created_at, CURRENT_TIMESTAMP)'
        )


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
