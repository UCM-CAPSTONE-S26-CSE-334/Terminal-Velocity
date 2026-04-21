import dotenv from 'dotenv'
import OpenAI from 'openai'
import { createApp } from './app.js'

dotenv.config()

const openai = new OpenAI({
  apiKey: process.env.OPENROUTER_API_KEY,
  baseURL: 'https://openrouter.ai/api/v1',
  defaultHeaders: {
    'HTTP-Referer': 'https://www.roblox.com/home',
    'X-Title': 'Physics Ball Game'
  }
})

const app = createApp(openai)
const PORT = process.env.PORT || 5500

app.listen(PORT, () => {
  console.log(`\nPhysics Ball Game → http://localhost:${PORT}\n`)
})
