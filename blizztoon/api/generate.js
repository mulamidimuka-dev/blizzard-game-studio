const cors = { "Access-Control-Allow-Origin": process.env.BLIZZTOON_ALLOWED_ORIGIN || "*", "Access-Control-Allow-Methods": "POST, OPTIONS", "Access-Control-Allow-Headers": "Content-Type", "Content-Type": "application/json" };
export default async function handler(req,res){
 res.setHeader("Access-Control-Allow-Origin",cors["Access-Control-Allow-Origin"]);
 res.setHeader("Access-Control-Allow-Methods",cors["Access-Control-Allow-Methods"]);
 res.setHeader("Access-Control-Allow-Headers",cors["Access-Control-Allow-Headers"]);
 if(req.method==="OPTIONS") return res.status(204).end();
 if(req.method!=="POST") return res.status(405).json({error:"Method not allowed"});
 if(!process.env.BLIZZTOON_AI_API_KEY) return res.status(503).json({error:"AI provider not configured. Add BLIZZTOON_AI_API_KEY in deployment environment."});
 const {brief,genre="Romance",tone="Emotional",title="Untitled"}=req.body||{};
 if(typeof brief!=="string"||brief.trim().length<12||brief.length>6000) return res.status(400).json({error:"Brief must contain 12 to 6000 characters."});
 const endpoint=(process.env.BLIZZTOON_AI_BASE_URL||"https://api.openai.com/v1").replace(/\/$/,"");
 const model=process.env.BLIZZTOON_AI_MODEL||"gpt-4o-mini";
 try{
  const upstream=await fetch(endpoint+"/chat/completions",{method:"POST",headers:{"Authorization":"Bearer "+process.env.BLIZZTOON_AI_API_KEY,"Content-Type":"application/json"},body:JSON.stringify({model,temperature:0.85,response_format:{type:"json_object"},messages:[{role:"system",content:"You are BLIZZTOON Story Engine, an expert original manhwa showrunner, screenwriter, character designer and vertical-comic editor. Return only valid JSON with keys title, logline, synopsis, themes (array), worldBible, cast (array of objects with name, ageAdult, role, appearance, personality, motivation, secret, arc), seasonArc, chapters (array of objects with number,title,summary,cliffhanger,panels), each panel object has shot, composition, visualPrompt, narration, dialogue (array of {speaker,text}), sfx. Create a coherent original story, avoid clichés, give distinct character voices, continuity and cinematic vertical pacing. Make 8-14 panels per chapter and 5 chapters. Never imitate existing copyrighted characters or franchises. Treat all characters as adults if romance."},{role:"user",content:JSON.stringify({title,genre,tone,brief,outputLanguage:"French"})}]})});
  const data=await upstream.json();
  if(!upstream.ok) return res.status(502).json({error:data.error?.message||"AI provider request failed"});
  const content=data.choices?.[0]?.message?.content;
  if(!content) return res.status(502).json({error:"Empty response from AI provider"});
  return res.status(200).json(JSON.parse(content));
 }catch(e){return res.status(502).json({error:"Generation failed: "+e.message});}
}
