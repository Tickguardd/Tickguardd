
from fastapi import FastAPI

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
