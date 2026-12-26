const $=i=>document.getElementById(i),el=(t,v='',c='')=>{const e=document.createElement(t);e.textContent=v;e.className=c;return e};
async function api(p,b,m){const t=sessionStorage.getItem('adm');const r=await fetch('/api'+p,{method:m||(b?'POST':'GET'),headers:{Accept:'application/json','Content-Type':'application/json',...(t&&{Authorization:'Bearer '+t})},body:b&&JSON.stringify(b)});if(r.status==204)return;const j=await r.json();if(r.status==401&&p!='/login'){sessionStorage.removeItem('adm');location.reload()}if(!r.ok){alert(j.message);throw Error(j.message)}return j}
function mulai(muat){const ada=sessionStorage.getItem('adm');$('masuk').hidden=!!ada;$('isi').hidden=!ada;if(ada)muat();
$('m').onsubmit=async e=>{e.preventDefault();sessionStorage.setItem('adm',(await api('/login',Object.fromEntries(new FormData(e.target)))).token);location.reload()};
$('keluar').onclick=async()=>{try{await api('/logout',null,'POST')}finally{sessionStorage.removeItem('adm');location.reload()}}}
