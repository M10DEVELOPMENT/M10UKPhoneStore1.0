const app=document.getElementById('app'), productsEl=document.getElementById('products'), cartEl=document.getElementById('cart');
let products=[], cart={}, paymentEnabled={cash:true,bank:true}, activeCategory='All', discount=0, toastTimer;
const currency=n=>'£'+Number(n||0).toLocaleString('en-GB');
const nui=(name,data={})=>fetch(`https://${GetParentResourceName()}/${name}`,{method:'POST',headers:{'Content-Type':'application/json; charset=UTF-8'},body:JSON.stringify(data)});
function showToast(message){const el=document.getElementById('toast');el.textContent=message;el.classList.add('show');clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.classList.remove('show'),2400);}
function productKey(p,i){return p.id||`${p.name}_${i+1}`;}
function openStore(data){
  products=(data.products||[]).map((p,i)=>({...p,id:productKey(p,i)})); paymentEnabled=data.payment||paymentEnabled;discount=Math.max(0,Math.min(90,Number(data.discount)||0));cart={};activeCategory='All';
  document.getElementById('brandName').textContent=data.brand?.name||'M10 UK Phone Store';document.getElementById('brandStudio').textContent=data.brand?.studio||'M10 DEVELOPMENT';document.getElementById('tagline').textContent=data.brand?.tagline||'Your next connection starts here.';
  document.querySelectorAll('[data-payment]').forEach(b=>b.disabled=!paymentEnabled[b.dataset.payment]);
  buildCategories();renderProducts();renderCart();app.classList.remove('hidden');
}
function buildCategories(){
  const el=document.getElementById('categories');el.innerHTML='';
  const cats=['All',...new Set(products.map(p=>p.category||'Other'))];
  cats.forEach(cat=>{const b=document.createElement('button');b.className='category'+(cat===activeCategory?' active':'');b.textContent=cat;b.onclick=()=>{activeCategory=cat;buildCategories();renderProducts();};el.append(b);});
}
function getPrice(p){return Math.floor(Number(p.price||0)*(100-discount)/100);}
function renderProducts(){
  const term=document.getElementById('search').value.toLowerCase();
  const shown=products.filter(p=>(activeCategory==='All'||(p.category||'Other')===activeCategory)&&`${p.label} ${p.description||''}`.toLowerCase().includes(term));
  document.getElementById('productCount').textContent=`${shown.length} products`;productsEl.innerHTML='';
  shown.forEach(p=>{
    const card=document.createElement('article');card.className='product'+(p.featured?' featured':'');
    const art=document.createElement('div');art.className='product-art';art.textContent=p.category==='Phones'?'▯':p.category==='Deals'?'%':'＋';
    const info=document.createElement('div');info.className='product-info';const title=document.createElement('h3');title.textContent=p.label;
    const desc=document.createElement('p');desc.textContent=p.description||'M10 mobile essentials';
    const bottom=document.createElement('div');bottom.className='product-bottom';const price=document.createElement('span');price.className='product-price';price.textContent=currency(getPrice(p));
    const add=document.createElement('button');add.className='add';add.textContent='ADD +';add.onclick=()=>{cart[p.id]=(cart[p.id]||0)+1;renderCart();};
    bottom.append(price,add);info.append(title,desc,bottom);card.append(art,info);productsEl.append(card);
  });
}
function renderCart(){
  const lines=Object.entries(cart).filter(([,q])=>q>0);const count=lines.reduce((s,[,q])=>s+q,0);let subtotal=0,final=0;
  document.getElementById('bagCount').textContent=count;cartEl.innerHTML='';
  if(!lines.length){cartEl.innerHTML='<div class="empty-icon">＋</div><strong>Your bag is empty</strong><p>Add a product to get started.</p>';}
  lines.forEach(([id,q])=>{const p=products.find(x=>x.id===id);if(!p)return;subtotal+=Number(p.price)*q;final+=getPrice(p)*q;
    const row=document.createElement('div');row.className='cart-item';const info=document.createElement('div');const name=document.createElement('strong');name.textContent=p.label;const price=document.createElement('small');price.textContent=currency(getPrice(p)*q);info.append(name,price);
    const qty=document.createElement('div');qty.className='quantity';const minus=document.createElement('button');minus.textContent='−';minus.onclick=()=>{cart[id]--;if(cart[id]<=0)delete cart[id];renderCart();};const number=document.createElement('b');number.textContent=q;const plus=document.createElement('button');plus.textContent='+';plus.onclick=()=>{cart[id]++;renderCart();};qty.append(minus,number,plus);row.append(info,qty);cartEl.append(row);
  });
  document.getElementById('subtotal').textContent=currency(subtotal);document.getElementById('saving').textContent='−'+currency(subtotal-final);document.getElementById('discountRow').style.display=discount>0?'flex':'none';document.getElementById('total').textContent=currency(final);
}
function closeStore(){app.classList.add('hidden');nui('close');}
document.getElementById('close').onclick=closeStore;document.getElementById('search').addEventListener('input',renderProducts);
document.querySelectorAll('[data-payment]').forEach(b=>b.onclick=()=>{if(!Object.keys(cart).length)return;const order={};Object.entries(cart).forEach(([id,q])=>order[id]=q);nui('purchase',{cart:order,payment:b.dataset.payment});});
window.addEventListener('message',e=>{const d=e.data||{};if(d.action==='open')openStore(d);if(d.action==='close')app.classList.add('hidden');if(d.action==='purchaseSuccess'){cart={};renderCart();showToast(d.message||'Purchase complete');}if(d.action==='purchaseFailed')showToast(d.message||'Purchase failed');});
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!app.classList.contains('hidden'))closeStore();});
