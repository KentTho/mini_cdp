from fastapi import FastAPI

app = FastAPI(title="Mini CDP Retail/F&B API")

@app.get("/health")
def health_check():
    """
    Health check endpoint to verify project structure.
    """
    return {
        "project": "mini-cdp-retail-fnb",
        "status": "structure_initialized",
        "version": "0.1.0"
    }

# TODO: Register business routers in later phases.
