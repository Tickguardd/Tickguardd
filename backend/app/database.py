
import os

from sqlalchemy import create_engine
from sqlalchemy.engine import URL
from sqlalchemy.orm import declarative_base, sessionmaker

# Read database configuration from environment variables.
# Credentials are never hardcoded in this file.
database_url = URL.create(
    drivername="postgresql+psycopg",
    username=os.environ["DATABASE_USER"],
    password=os.environ["DATABASE_PASSWORD"],
    host=os.environ["DATABASE_HOST"],
    port=int(os.environ.get("DATABASE_PORT", "5432")),
    database=os.environ["DATABASE_NAME"],
)

# Create the database engine.
engine = create_engine(
    database_url,
    pool_pre_ping=True,
)

# Create database sessions.
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

# Base class for future database models.
Base = declarative_base()


# Provide a database session to API endpoints.
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
