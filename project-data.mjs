import { getStore } from "@netlify/blobs";
const store = getStore("karuarasa-project");
export default async (req) => {
  if (req.method === "GET") return Response.json((await store.get("state",{type:"json"})) || {reports:[],schedules:{},complaints:[]},{headers:{"Cache-Control":"no-store"}});
  if (req.method === "POST") {
    let body; try { body=await req.json(); } catch { return Response.json({error:"Invalid JSON"},{status:400}); }
    if (!Array.isArray(body.reports) || !body.schedules || typeof body.schedules!=="object") return Response.json({error:"Invalid data"},{status:400});
    await store.setJSON("state",{reports:body.reports,schedules:body.schedules,complaints:body.complaints||[],updatedAt:new Date().toISOString()});
    return Response.json({ok:true});
  }
  return new Response("Method not allowed",{status:405});
};
