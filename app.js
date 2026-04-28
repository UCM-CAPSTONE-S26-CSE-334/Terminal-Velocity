import express from 'express'
import { readFileSync } from 'fs'
import { fileURLToPath } from 'url'
import { dirname, join } from 'path'
import rateLimit from 'express-rate-limit'

const __dirname = dirname(fileURLToPath(import.meta.url))
const levelData = JSON.parse(readFileSync(join(__dirname, './levelData.json'), 'utf-8'))

const aiLimiter = rateLimit({
  windowMs: 60 * 1000,
  max: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'Too many requests from this IP. Please wait a minute and try again.' }
})

export function createApp(openai) {
  const app = express()

  app.get('/', (_req, res) => {
    res.sendStatus(200)
  })

  // GET /api/aiHelper/:levelId/:promptId
  // promptId 0 = minor hints + equations (no values), promptId 1 = full step-by-step with different numbers
  app.get('/api/aiHelper/:levelId/:promptId', aiLimiter, async (req, res) => {
    const { levelId, promptId } = req.params

    const level = levelData[levelId]
    if (!level) {
      return res.status(404).json({ error: `Level ${levelId} not found.` })
    }

    if (promptId !== '0' && promptId !== '1') {
      return res.status(400).json({ error: 'promptId must be 0 or 1.' })
    }

    if (level.problemType === 'freeplay') {
      return res.status(400).json({ error: 'This level has no physics problem to hint.' })
    }

    const equationList = level.equations.join(', ')

    let userPrompt
    if (promptId === '0') {
      userPrompt =
        `A student in a physics game is stuck on this problem:\n\n"${level.text}"\n\n` +
        `Give them minor hints to point them in the right direction without solving it. ` +
        `Also list the relevant equations they will need: ${equationList}. ` +
        `Do NOT substitute any numbers into the equations. Keep the response short and encouraging.`
    } else {
      userPrompt =
        `A student in a physics game just solved this type of problem:\n\n"${level.text}"\n\n` +
        `Create a complete step-by-step worked solution for a problem of the SAME TYPE but with DIFFERENT numbers. ` +
        `Show every step clearly, including which equations are used (${equationList}) and how the numbers are substituted. ` +
        `Make up reasonable new values for all variables. Do not use the original numbers from the problem above.`
    }

    try {
      const completion = await openai.chat.completions.create({
        model: 'openai/gpt-4o-mini',
        messages: [
          {
            role: 'system',
            content: 'You are a helpful physics tutor assisting students who are learning kinematics through a Roblox game. Be clear, concise, and educational. IMPORTANT: Do not use LaTeX formatting under any circumstances. Use standard Unicode symbols instead (√, ±, π, ∫, etc.). For exponents use Unicode superscripts like x² or x³. For fractions use plain text grouping like (a+b)/(c+d). For derivatives use standard notation like d/dx. The responses are displayed inside Roblox text labels which do not support LaTeX.'
          },
          {
            role: 'user',
            content: userPrompt
          }
        ]
      })

      const responseText = completion.choices[0].message.content
      res.json({ levelId, promptId, response: responseText })
    } catch (err) {
      console.error('OpenRouter error:', err)
      res.status(500).json({ error: 'Failed to get AI response.' })
    }
  })

  return app
}
