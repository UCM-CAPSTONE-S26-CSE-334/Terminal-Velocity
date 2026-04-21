import { jest, describe, test, expect, beforeEach } from '@jest/globals'
import request from 'supertest'
import { createApp } from './app.js'

// Mock OpenAI client injected via createApp — no real API calls made
const mockCreate = jest.fn()
const mockOpenai = {
  chat: {
    completions: {
      create: mockCreate
    }
  }
}

const app = createApp(mockOpenai)

beforeEach(() => {
  jest.clearAllMocks()
})

// ---------------------------------------------------------------------------
// GET /
// ---------------------------------------------------------------------------
describe('GET /', () => {
  test('returns 200', async () => {
    const res = await request(app).get('/')
    expect(res.status).toBe(200)
  })
})

// ---------------------------------------------------------------------------
// GET /api/aiHelper/:levelId/:promptId
// ---------------------------------------------------------------------------
describe('GET /api/aiHelper/:levelId/:promptId', () => {
  test('returns AI response for level 1 with promptId 0 (hints)', async () => {
    mockCreate.mockResolvedValue({
      choices: [{ message: { content: 'Here is a hint for level 1.' } }]
    })

    const res = await request(app).get('/api/aiHelper/1/0')
    expect(res.status).toBe(200)
    expect(res.body).toMatchObject({
      levelId: '1',
      promptId: '0',
      response: 'Here is a hint for level 1.'
    })
    expect(mockCreate).toHaveBeenCalledTimes(1)
  })

  test('returns AI response for level 2 with promptId 1 (example solution)', async () => {
    mockCreate.mockResolvedValue({
      choices: [{ message: { content: 'Step 1: find time using h = (1/2)*g*t^2...' } }]
    })

    const res = await request(app).get('/api/aiHelper/2/1')
    expect(res.status).toBe(200)
    expect(res.body).toMatchObject({
      levelId: '2',
      promptId: '1',
      response: 'Step 1: find time using h = (1/2)*g*t^2...'
    })
    expect(mockCreate).toHaveBeenCalledTimes(1)
  })

  test('returns AI response for level 4 with promptId 0', async () => {
    mockCreate.mockResolvedValue({
      choices: [{ message: { content: 'Try using the free fall equation.' } }]
    })

    const res = await request(app).get('/api/aiHelper/4/0')
    expect(res.status).toBe(200)
    expect(res.body.response).toBe('Try using the free fall equation.')
  })

  test('passes a hints prompt (promptId 0) that does NOT ask for substituted values', async () => {
    mockCreate.mockResolvedValue({
      choices: [{ message: { content: 'hint' } }]
    })

    await request(app).get('/api/aiHelper/1/0')
    const calledPrompt = mockCreate.mock.calls[0][0].messages[1].content
    expect(calledPrompt).toMatch(/do not substitute any numbers/i)
  })

  test('passes a solution prompt (promptId 1) that asks for different numbers', async () => {
    mockCreate.mockResolvedValue({
      choices: [{ message: { content: 'solution' } }]
    })

    await request(app).get('/api/aiHelper/1/1')
    const calledPrompt = mockCreate.mock.calls[0][0].messages[1].content
    expect(calledPrompt).toMatch(/different numbers/i)
  })

  test('returns 404 for a level that does not exist', async () => {
    const res = await request(app).get('/api/aiHelper/999/0')
    expect(res.status).toBe(404)
    expect(res.body.error).toMatch(/not found/i)
    expect(mockCreate).not.toHaveBeenCalled()
  })

  test('returns 400 for promptId that is not 0 or 1', async () => {
    const res = await request(app).get('/api/aiHelper/1/5')
    expect(res.status).toBe(400)
    expect(res.body.error).toMatch(/promptId must be 0 or 1/i)
    expect(mockCreate).not.toHaveBeenCalled()
  })

  test('returns 400 for the freeplay level (level 3)', async () => {
    const res = await request(app).get('/api/aiHelper/3/0')
    expect(res.status).toBe(400)
    expect(res.body.error).toMatch(/no physics problem/i)
    expect(mockCreate).not.toHaveBeenCalled()
  })

  test('returns 500 when the OpenAI call throws', async () => {
    mockCreate.mockRejectedValue(new Error('Network error'))

    const res = await request(app).get('/api/aiHelper/1/0')
    expect(res.status).toBe(500)
    expect(res.body.error).toMatch(/failed to get ai response/i)
  })
})
