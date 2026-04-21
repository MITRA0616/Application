from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import os
import requests
from dotenv import load_dotenv
from openai import OpenAI

# Load environment variables
load_dotenv()

# API Keys
OPENROUTER_API_KEY = os.getenv("OPENROUTER_API_KEY")
GROQ_API_KEY = os.getenv("GROQ_API_KEY")

# Clients
openai_client = OpenAI(api_key=os.getenv("OPENAI_API_KEY")) if os.getenv("OPENAI_API_KEY") else None
openrouter_client = OpenAI(
    api_key=OPENROUTER_API_KEY,
    base_url="https://openrouter.ai/api/v1",
) if OPENROUTER_API_KEY else None

# FastAPI App
app = FastAPI(
    title="Mitra Multi-AI API",
    description="Unified API for ChatGPT, Gemini, Claude, Grok, and Llama",
    version="1.1.0"
)

# CORS (allow Flutter frontend)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Request body model
class ChatRequest(BaseModel):
    message: str
    history: list = []

# ----------------------
# ChatGPT Endpoint
# ----------------------
@app.post("/chatgpt")
async def chatgpt_chat(request: ChatRequest):
    if not openai_client:
        return {"reply": "OpenAI API Key not configured."}
    try:
        messages = request.history + [{"role": "user", "content": request.message}]
        response = openai_client.chat.completions.create(
            model="gpt-4o-mini",
            messages=messages
        )
        reply = response.choices[0].message.content
        return {"reply": reply}
    except Exception as e:
        return {"reply": f"ChatGPT Error: {str(e)}"}

# ----------------------
# Nemotron Endpoint (via OpenRouter)
# ----------------------
@app.post("/nemotron")
async def nemotron_chat(request: ChatRequest):
    if not openrouter_client:
        return {"reply": "OpenRouter API Key not configured."}
    try:
        messages = request.history + [{"role": "user", "content": request.message}]
        response = openrouter_client.chat.completions.create(
            model="nvidia/nemotron-3-super-120b-a12b:free",
            messages=messages
        )
        reply = response.choices[0].message.content
        return {"reply": reply}
    except Exception as e:
        return {"reply": f"Nemotron (OpenRouter) Error: {str(e)}"}
        
# ----------------------
# GLM-4.5 Air Endpoint (via OpenRouter)
# ----------------------
@app.post("/glmair")
async def glmair_chat(request: ChatRequest):
    if not openrouter_client:
        return {"reply": "OpenRouter API Key not configured."}
    try:
        messages = request.history + [{"role": "user", "content": request.message}]
        response = openrouter_client.chat.completions.create(
            model="z-ai/glm-4.5-air:free",
            messages=messages
        )
        reply = response.choices[0].message.content
        return {"reply": reply}
    except Exception as e:
        return {"reply": f"GLM-4.5 Air Error: {str(e)}"}

# ----------------------
# Llama (via Groq) Endpoint
# ----------------------
@app.post("/llama")
async def llama_chat(request: ChatRequest):
    if not GROQ_API_KEY:
        return {"reply": "Llama (Groq) API Key not configured."}
    try:
        headers = {
            "Authorization": f"Bearer {GROQ_API_KEY}",
            "Content-Type": "application/json"
        }
        payload = {
            "model": "llama-3.1-70b-versatile",
            "messages": [{"role": "user", "content": request.message}]
        }
        response = requests.post("https://api.groq.com/openai/v1/chat/completions", json=payload, headers=headers)
        data = response.json()
        return {"reply": data['choices'][0]['message']['content']}
    except Exception as e:
        return {"reply": f"Llama Error: {str(e)}"}

# ----------------------
# Health Check
# ----------------------
@app.get("/")
async def root():
    return {"status": "ok", "message": "Multi-AI Chat API is running 🚀"}

