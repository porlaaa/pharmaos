// Loopback-only demo. No existing database or AWS connection is used.
const {local}=require('./backend/scripts/local.cjs')
const {buildApp}=require('./backend/dist/app.js')
const path=require('node:path')
const net=require('node:net')
async function check(port){await new Promise((ok,no)=>{const s=net.createServer();s.once('error',no);s.listen(port,'127.0.0.1',()=>s.close(ok))})}
async function main(){
 const pw=process.env.DEMO_PASSWORD
 if(!pw||pw.length<12||Buffer.byteLength(pw)>72)throw Error('password')
 delete process.env.DEMO_PASSWORD
 const test=process.env.PHARMA_TEST==="1",web=test?35173:5173,api=test?33001:3000
 const mode=process.argv.includes('--clean')?'clean':'demo'
 const mobile=!test && process.argv.includes('--mobile-https')
 if(mobile && !(process.env.PHARMA_PHONE_IP && process.env.PHARMA_PHONE_CERT && process.env.PHARMA_PHONE_KEY)){
  console.error('Mobile HTTPS requires IP, certificate and key. Use start-mobile.ps1.')
  process.exitCode=1
  return
 }
 await Promise.all([check(web),check(api)])
 const cluster=await local(pw,mode)
 let app,vite,phone
 const cancel=require("./backend/dist/scheduler.js").schedule(cluster.db,cluster.jobs)
 async function stop(){cancel();try{if(phone)await new Promise(done=>phone.close(done));await vite?.close();await app?.close()}finally{await cluster.close()}}
 try{
 ;({app}=await buildApp(cluster.db))
 await app.listen(api,'127.0.0.1')
 const {createServer}=await import('./frontend/node_modules/vite/dist/node/index.js')
 const root=path.resolve(__dirname,'frontend')
 vite=await createServer({root,...(test?{cacheDir:path.join(root,'node_modules','.vite-test')}:{}),server:{port:web,proxy:{'/api':'http://127.0.0.1:'+api}},configFile:path.join(root,'vite.config.ts')})
 await vite.listen()
 if(mobile){
  phone=await require("./backend/scripts/mobile.cjs").mobile(app,{host:process.env.PHARMA_PHONE_IP,cert:process.env.PHARMA_PHONE_CERT,key:process.env.PHARMA_PHONE_KEY})
  console.log("Mobile HTTPS demo ready on port 8443")
 }
 if(!test)console.log('PharmaOS http://127.0.0.1:5173 | '+(mode==='clean'?'Clean onboarding | admin':'Demo | demo-1')+' | Swagger http://127.0.0.1:3000/docs')
 process.once('SIGINT',stop);process.once('SIGTERM',stop)
 if(process.send){process.send('ready');process.once('message',async m=>{if(m==='stop'){await stop();process.exit(0)}})}
 }catch(e){await stop();throw e}
}
main().catch(e=>{console.error('Local startup failed',e.code||'check build and demo password');process.exit(1)})
