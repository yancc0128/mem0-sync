import os
import sqlite3
import uuid
from contextlib import asynccontextmanager, closing
from datetime import datetime, timezone
from typing import Optional

from fastapi import Depends, FastAPI, Header, HTTPException, Query
from fastapi.responses import PlainTextResponse
from pydantic import BaseModel

DATABASE_PATH = os.getenv("DATABASE_PATH", "./mem0.db")
ADMIN_TOKEN = os.getenv("ADMIN_TOKEN", "")

@asynccontextmanager
async def lifespan(app: FastAPI):
    with closing(connect()) as db:
        db.execute(
            "CREATE TABLE IF NOT EXISTS memories "
            "(id TEXT PRIMARY KEY, user_token TEXT, content TEXT, created_at TEXT)"
        )
        db.execute(
            "CREATE TABLE IF NOT EXISTS tokens "
            "(user_token TEXT PRIMARY KEY, user_name TEXT, created_at TEXT)"
        )
        db.commit()
    yield


app = FastAPI(title="mem0-sync", version="1.0.0", lifespan=lifespan)


class MemoryInput(BaseModel):
    content: str


class TokenInput(BaseModel):
    user: str


def connect() -> sqlite3.Connection:
    connection = sqlite3.connect(DATABASE_PATH)
    connection.row_factory = sqlite3.Row
    return connection


def now() -> str:
    return datetime.now(timezone.utc).isoformat()


def supplied_token(
    authorization: Optional[str] = Header(default=None),
    token: Optional[str] = Query(default=None),
) -> str:
    if authorization:
        scheme, separator, value = authorization.partition(" ")
        if scheme.lower() == "bearer" and separator and value.strip():
            return value.strip()
    if token:
        return token
    raise HTTPException(status_code=401, detail="Missing bearer token")


def require_admin(token: str = Depends(supplied_token)) -> str:
    if not ADMIN_TOKEN:
        raise HTTPException(status_code=503, detail="ADMIN_TOKEN is not configured")
    if token != ADMIN_TOKEN:
        raise HTTPException(status_code=403, detail="Invalid admin token")
    return token


@app.get("/v1/memory", response_class=PlainTextResponse)
def list_memories(token: str = Depends(supplied_token)) -> str:
    with closing(connect()) as db:
        rows = db.execute(
            "SELECT id, content FROM memories WHERE user_token = ? ORDER BY created_at",
            (token,),
        ).fetchall()
    return "\n".join(f"[{row['id']}] {row['content']}" for row in rows)


@app.post("/v1/memory")
def create_memory(body: MemoryInput, token: str = Depends(supplied_token)) -> dict:
    content = body.content.strip()
    if not content:
        raise HTTPException(status_code=422, detail="Content cannot be empty")
    memory_id = str(uuid.uuid4())
    with closing(connect()) as db:
        db.execute(
            "INSERT INTO memories (id, user_token, content, created_at) VALUES (?, ?, ?, ?)",
            (memory_id, token, content, now()),
        )
        db.commit()
    return {"id": memory_id, "content": content}


@app.delete("/v1/memory/{memory_id}")
def delete_memory(memory_id: str, token: str = Depends(supplied_token)) -> dict:
    with closing(connect()) as db:
        cursor = db.execute(
            "DELETE FROM memories WHERE id = ? AND user_token = ?", (memory_id, token)
        )
        db.commit()
    if cursor.rowcount == 0:
        raise HTTPException(status_code=404, detail="Memory not found")
    return {"deleted": memory_id}


@app.get("/v1/admin/tokens", dependencies=[Depends(require_admin)])
def list_tokens() -> list:
    with closing(connect()) as db:
        rows = db.execute(
            "SELECT user_token, user_name, created_at FROM tokens ORDER BY created_at"
        ).fetchall()
    return [
        {"token": row["user_token"], "user": row["user_name"], "created_at": row["created_at"]}
        for row in rows
    ]


@app.post("/v1/admin/tokens", dependencies=[Depends(require_admin)])
def create_token(body: TokenInput) -> dict:
    user = body.user.strip()
    if not user:
        raise HTTPException(status_code=422, detail="User cannot be empty")
    token = str(uuid.uuid4())
    with closing(connect()) as db:
        db.execute(
            "INSERT INTO tokens (user_token, user_name, created_at) VALUES (?, ?, ?)",
            (token, user, now()),
        )
        db.commit()
    return {"token": token}
