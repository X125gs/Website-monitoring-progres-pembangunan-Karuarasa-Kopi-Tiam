import { getStore } from "@netlify/blobs";
const store=getStore("karuarasa-photos");
export default async (req) => {
 const url=new URL(req.url), key=url.searchParams.get("key");
 if(req.method==="GET" && key){
   const item=await store.get(key,{type:"json"}); if(!item)return new Response("Not found",{status:404});
   const [head,b64]=item.blob.split(",",2),mime=(head.match(/^data:([^;]+)/)||[])[1]||"image/jpeg";
   return new Response(Uint8Array.from(atob(b64),c=>c.charCodeAt(0)),{headers:{"Content-Type":mime,"Cache-Control":"public,max-age=300"}});
 }
 if(req.method==="GET"){
   const {blobs}=await store.list(); const out=[];
   for(const b of blobs){const x=await store.get(b.key,{type:"json"});if(x)out.push({...x,blob:undefined,url:"/.netlify/functions/project-photos?key="+encodeURIComponent(b.key)});}
   return Response.json(out,{headers:{"Cache-Control":"no-store"}});
 }
 if(req.method==="POST"){
   let x;try{x=await req.json()}catch{return Response.json({error:"Invalid JSON"},{status:400})}
   if(!x.blob||!String(x.blob).startsWith("data:image/"))return Response.json({error:"Invalid image"},{status:400});
   const id=crypto.randomUUID();await store.setJSON(id,{id,name:x.name||"foto",type:x.type||"image/jpeg",date:x.date||"",scope:x.scope||"",job:x.job||"",stage:x.stage||"",description:x.description||"",blob:x.blob});
   return Response.json({ok:true,id});
 }
 if(req.method==="DELETE"){
   if(key)await store.delete(key);else{const {blobs}=await store.list();await Promise.all(blobs.map(b=>store.delete(b.key)));}
   return Response.json({ok:true});
 }
 return new Response("Method not allowed",{status:405});
};
