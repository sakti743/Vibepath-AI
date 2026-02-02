import os
import uvicorn
import google.generativeai as genai
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# 1. CORS CONFIGURATION
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 2. GEMINI INITIALIZATION
# Apni Google AI Studio key yahan dalein
GEMINI_API_KEY = "YOUR_GEMINI_API_KEY_HERE" 
genai.configure(api_key=GEMINI_API_KEY)

# Model configuration (Gemini 2.5 Flash is recommended for speed)
model = genai.GenerativeModel('gemini-2.5-flash')

# --- ENDPOINT 1: RECOMMENDATIONS ---
@app.get("/get-vibe")
async def get_vibe(
    mood: str, 
    city: str, 
    age: int, 
    gender: str,
    intent: str,
    group_type: str,
    group_size: int = 1
):
    try:
        prompt = (
            f"You are a travel expert. Suggest exactly 10 {mood} locations in {city} "
            f"for a {age}-year-old {gender} traveling for {intent}.\n"
            f"Group Context: Traveling as a {group_type} with a total of {group_size} people.\n\n"
            f"RULES:\n"
            f"- If group_size is large (>5), suggest spacious places like large parks or group-friendly restaurants.\n"
            f"- If group_type is 'Solo', suggest safe, intimate, or social spots.\n"
            f"- Consider age ({age}) for physical accessibility.\n"
            "Format: Numbered list '1. Name: 1-sentence description'. No intro/outro."
        )
        
        # Gemini call
        response = model.generate_content(prompt)
        
        full_text = response.text
        # Line by line split karke list banana
        recommendations = [line.strip() for line in full_text.split('\n') if line.strip()]
        
        return {"recommendations": recommendations[:10]}

    except Exception as e:
        print(f"!!! ERROR: {str(e)}")
        raise HTTPException(status_code=500, detail="Gemini AI Service Error")

# --- ENDPOINT 2: AI CHAT FOR DOUBTS ---
@app.get("/ask-ai")
async def ask_ai(question: str, context: str = ""):
    try:
        prompt = (
            f"You are the VibePath AI Assistant. The user is asking a doubt about travel. "
            f"Context (Current City/Interest): {context}. "
            f"Question: {question}\n"
            "Provide a helpful, concise, and professional answer in 2-3 sentences."
        )
        
        response = model.generate_content(prompt)

        return {"answer": response.text}

    except Exception as e:
        print(f"!!! CHAT ERROR: {str(e)}")
        raise HTTPException(status_code=500, detail="Gemini Chat Error")

# 3. SERVER STARTUP
if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)