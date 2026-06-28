// @ts-ignore: Deno runtime — types provided by deno.json compilerOptions
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

// Extracts base64 data and MIME type from either a plain base64 string or a data URI.
// Falls back to the caller-supplied mimeType, then 'image/jpeg'.
function parseImageData(
  image: string,
  fallbackMime: string,
): { data: string; mimeType: string } {
  const dataUriMatch = image.match(/^data:(image\/[a-zA-Z+]+);base64,(.+)$/s);
  if (dataUriMatch) {
    return { mimeType: dataUriMatch[1], data: dataUriMatch[2] };
  }
  return { mimeType: fallbackMime, data: image };
}

const PROMPT = `You are an academic result parser. Analyze this student result/marksheet image and extract the data into JSON.

Return ONLY a valid JSON object with these fields (omit fields you cannot find):
{
  "studentName": "string",
  "standard": "string (e.g. 10th SSC, 12th HSC, 1st, 2nd ...)",
  "year": number,
  "schoolName": "string",
  "percentage": number,
  "grade": "string (A+, A, B+, B, C, D, F)",
  "subjects": [
    { "subject": "string", "marks_obtained": number, "total_marks": number }
  ]
}

Rules:
- standard must be one of: 1st, 2nd, 3rd, 4th, 5th, 6th, 7th, 8th, 9th, 10th SSC, 11th, 12th HSC
- year is the exam year as a 4-digit number
- percentage is a decimal number (e.g. 85.5)
- Return only the JSON, no explanation, no markdown fences`;

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  let body: { image?: unknown; mimeType?: unknown };
  try {
    body = await req.json();
  } catch {
    return jsonResponse({ error: 'Invalid JSON body' }, 400);
  }

  if (!body.image || typeof body.image !== 'string') {
    return jsonResponse({ error: 'image (base64 string or data URI) is required' }, 400);
  }

  // @ts-ignore: Deno global
  const apiKey = Deno.env.get('GEMINI_API_KEY');
  if (!apiKey) {
    return jsonResponse({ error: 'Server misconfiguration: GEMINI_API_KEY not set' }, 500);
  }

  // Allow dynamic model selection via GEMINI_MODEL env var, defaulting to gemini-3.5-flash
  // @ts-ignore: Deno global
  const model = Deno.env.get('GEMINI_MODEL') || 'gemini-3.5-flash';

  const fallbackMime =
    typeof body.mimeType === 'string' ? body.mimeType : 'image/jpeg';
  const { data, mimeType } = parseImageData(body.image, fallbackMime);

  let geminiResponse: Response;
  try {
    geminiResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                { inline_data: { mime_type: mimeType, data } },
                { text: PROMPT },
              ],
            },
          ],
          generationConfig: { temperature: 0.1, maxOutputTokens: 2048 },
        }),
      },
    );
  } catch (networkErr) {
    return jsonResponse({ error: `Network error calling Gemini: ${networkErr}` }, 502);
  }

  if (!geminiResponse.ok) {
    const errText = await geminiResponse.text();
    return jsonResponse(
      { error: `Gemini API returned ${geminiResponse.status}`, detail: errText },
      502,
    );
  }

  const geminiData = await geminiResponse.json();
  const rawText: string = geminiData.candidates?.[0]?.content?.parts?.[0]?.text ?? '';

  if (!rawText) {
    return jsonResponse({ error: 'Gemini returned an empty response' }, 502);
  }

  const jsonText = rawText.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim();

  let extracted: unknown;
  try {
    extracted = JSON.parse(jsonText);
  } catch {
    return jsonResponse(
      { error: 'Failed to parse Gemini output as JSON', raw: jsonText },
      502,
    );
  }

  return jsonResponse(extracted);
});
