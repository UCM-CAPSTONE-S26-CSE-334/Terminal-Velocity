import express from 'express'
import dotenv from 'dotenv'
import OpenAI from 'openai'

dotenv.config()

const openai = new OpenAI({
  apiKey: process.env.OPENROUTER_API_KEY,
  baseURL: 'https://openrouter.ai/api/v1',
  defaultHeaders: {
    'HTTP-Referer': 'https://s26-cse-334-7.onrender.com',
    'X-Title': 'Calculus Combine'
  }
})

const app = express()
const PORT = process.env.PORT || 5500

// Page Endpoints
app.get('/', (req, res) => {
    res.sendStatus(200)
})

// Start Server
app.listen(PORT, () => {
  console.log(`\nCalculus Combine → http://localhost:${PORT}\n`)
})