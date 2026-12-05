const cards=[...document.querySelectorAll('.server-card')];
const statusText=document.getElementById('statusText');
const statusSub=document.getElementById('statusSub');
const connectBtn=document.getElementById('connectBtn');
const connectLabel=document.getElementById('connectLabel');
const sessionTime=document.getElementById('sessionTime');
const card=document.querySelector('.connection-card');
const notice=document.getElementById('demoNotice');
let selected=cards[0], connected=false, seconds=0, ticker=null;
function selectServer(el){cards.forEach(c=>{c.classList.remove('selected');c.querySelector('.check').textContent=''});selected=el;el.classList.add('selected');el.querySelector('.check').textContent='✓';}
cards.forEach(el=>el.addEventListener('click',()=>{if(!connected)selectServer(el)}));
document.getElementById('autoBtn').addEventListener('click',()=>{if(!connected){const fastest=[...cards].sort((a,b)=>+a.dataset.ping-+b.dataset.ping)[0];selectServer(fastest)}});
connectBtn.addEventListener('click',()=>{
  // This is deliberately a UI-only preview. Never label it protected without a real OS VPN tunnel.
  connected=!connected;
  if(connected){
    statusText.textContent='PREVIEW ACTIVE';
    statusSub.textContent='No encrypted tunnel is running';
    connectLabel.textContent='DISCONNECT PREVIEW';
    card.classList.add('connected');
    notice.textContent='Preview state only — your internet traffic is NOT protected.';
    seconds=0;ticker=setInterval(()=>{seconds++;const h=String(Math.floor(seconds/3600)).padStart(2,'0'),m=String(Math.floor(seconds%3600/60)).padStart(2,'0'),s=String(seconds%60).padStart(2,'0');sessionTime.textContent=`${h}:${m}:${s}`},1000);
  }else{
    statusText.textContent='NOT CONNECTED';statusSub.textContent='Your traffic is not protected';
    connectLabel.textContent='CONNECT';card.classList.remove('connected');notice.textContent='Preview only — no VPN tunnel is active yet.';
    clearInterval(ticker);sessionTime.textContent='00:00:00';
  }
});
document.getElementById('profileBtn').addEventListener('click',()=>alert('Account setup will be added in the next build phase.'));
if('serviceWorker' in navigator) window.addEventListener('load',()=>navigator.serviceWorker.register('./sw.js').catch(()=>{}));