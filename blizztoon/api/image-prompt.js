export default async function handler(req,res){
 res.setHeader("Access-Control-Allow-Origin",process.env.BLIZZTOON_ALLOWED_ORIGIN||"*");
 res.setHeader("Access-Control-Allow-Methods","POST, OPTIONS");res.setHeader("Access-Control-Allow-Headers","Content-Type");
 if(req.method==="OPTIONS")return res.status(204).end();if(req.method!=="POST")return res.status(405).json({error:"Method not allowed"});
 const {character,scene,style="premium Korean full-color manhwa"}=req.body||{};
 if(!scene||typeof scene!=="string"||scene.length>3000)return res.status(400).json({error:"A scene description is required."});
 const prompt=[style,"original vertical manhwa illustration, polished professional line art, expressive faces, consistent character design.",character||"",scene,"No text, no speech bubbles, no watermark."].filter(Boolean).join(" ");
 return res.status(200).json({prompt,providerReady:!!process.env.BLIZZTOON_IMAGE_API_URL,notice:process.env.BLIZZTOON_IMAGE_API_URL?"Image provider endpoint configured.":"Connect an image generation provider using BLIZZTOON_IMAGE_API_URL and its server-side key to render this prompt."});
}
