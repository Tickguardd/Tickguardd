from fastapi import FastAPI, HTTPException
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from app.database import engine
app = FastAPI(
    title="Tickguardd API",
    description="Backend API for the Tickguardd simulated trading platform.",
    version="0.1.0",
)
@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "application": "tickguardd-api",
    }
@app.get("/ready")
async def readiness_check():
    return {
        "status": "ready",
        "application": "tickguardd-api",
    }
@app.get("/db-health")
def database_health_check():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
        return {
            "status": "connected",
            "database": "postgresql",
        }
    except SQLAlchemyError:
        raise HTTPException(
            status_code=503,
            detail="Database connection unavailable",
        )
