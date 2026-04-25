from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware

from app.core.firebase import init_firebase
from app.core.gemini import init_gemini
from app.api import auth, learning, reality_bridge, reality_lab, voice, impact

app = FastAPI(
    title="RCLOS – Reality-Centric Learning OS",
    description="Backend API for the RCLOS Flutter mobile app",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# ── CORS (Flutter mobile doesn't need CORS, but useful for dev tools) ─────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


# ── Startup ───────────────────────────────────────────────────────────────────
@app.on_event("startup")
async def startup():
    init_firebase()
    init_gemini()


# ── Global error handler ──────────────────────────────────────────────────────
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content={"error": "Internal server error", "detail": str(exc)},
    )


# ── Routers ───────────────────────────────────────────────────────────────────
app.include_router(auth.router)
app.include_router(learning.router)
app.include_router(reality_bridge.router)
app.include_router(reality_lab.router)
app.include_router(voice.router)
app.include_router(impact.router)


@app.get("/", tags=["Health"])
async def root():
    return {"status": "ok", "app": "RCLOS", "version": "1.0.0"}


@app.get("/health", tags=["Health"])
async def health():
    return {"status": "healthy"}
