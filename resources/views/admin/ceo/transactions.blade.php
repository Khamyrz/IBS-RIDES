<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{{ $pageTitle }}</title><link rel="stylesheet" href="{{ $assetPrefix }}admin.css"><style>.navigation-link{display:block;padding:7px 9px;border:1px solid var(--line);border-radius:8px;background:#fff;color:var(--muted);font-size:13px;font-weight:700;text-decoration:none}.navigation-link.active{border-color:var(--primary);background:var(--primary);color:#fff}.ceo-toast{position:fixed;z-index:50;right:18px;bottom:18px;padding:14px 18px;border-radius:10px;background:var(--primary-dark);color:#fff}.ceo-toast.error{background:var(--danger)}.row-actions{display:flex;align-items:center;gap:6px;flex-wrap:nowrap;width:max-content}.row-actions .button,.row-actions .badge{white-space:nowrap}.topbar{position:sticky;top:0;z-index:60;background:var(--canvas)}.navigation{position:sticky;top:82px;align-self:start;max-height:calc(100vh - 100px);overflow-y:auto;z-index:50}.ceo-setter-shortcut{position:fixed;left:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;border:0;border-radius:50%;background:var(--primary);color:#fff;box-shadow:0 8px 24px rgb(22 53 47 / 28%);text-decoration:none}.ceo-setter-shortcut:hover,.ceo-setter-shortcut:focus-visible{background:var(--primary-dark);color:#fff;transform:translateY(-2px)}.ceo-setter-shortcut svg{width:25px;height:25px}@media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;background:var(--canvas)}.navigation-link{flex:0 0 auto}}</style></head>
<body><div class="shell"><header class="topbar"><a class="brand" href="{{ $assetPrefix }}index"><span class="brand-mark">IBS</span><span>IBS-RIDES<small>Administration portal</small></span></a><div class="account-area"><span id="ceo-user">Loading account…</span><span class="badge">CEO</span><button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button></div></header>
<main id="workspace"><section class="welcome-row"><div><p class="eyebrow">CEO portal</p><h1>Top-up Transactions</h1></div></section><nav class="navigation" aria-label="CEO pages"><a class="navigation-link" href="../CEO/dashboard">Dashboard</a><a class="navigation-link" href="../CEO/accounts">Accounts</a><a class="navigation-link" href="../CEO/reports">Reports</a><a class="navigation-link" href="../CEO/setter">Setter</a><a class="navigation-link" href="../CEO/top-up">Top-up</a><a class="navigation-link active" href="../CEO/transactions">Transactions</a></nav><section id="ceo-content" class="module-content"><p class="empty">Loading top-up requests…</p></section></main></div><a class="ceo-setter-shortcut" href="../CEO/setter" aria-label="Open Setter" title="Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 8.5a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7Z"/><path d="m19.4 15 .1.1a1.8 1.8 0 0 1-2.5 2.5l-.1-.1a1.8 1.8 0 0 0-3 .8v.2a1.8 1.8 0 0 1-3.6 0v-.2a1.8 1.8 0 0 0-3-.8l-.1.1a1.8 1.8 0 0 1-2.5-2.5l.1-.1a1.8 1.8 0 0 0-.8-3h-.2a1.8 1.8 0 0 1 0-3.6h.2a1.8 1.8 0 0 0 .8-3l-.1-.1a1.8 1.8 0 0 1 2.5-2.5l.1.1a1.8 1.8 0 0 0 3-.8v-.2a1.8 1.8 0 0 1 3.6 0v.2a1.8 1.8 0 0 0 3 .8l.1-.1a1.8 1.8 0 0 1 2.5 2.5l-.1.1a1.8 1.8 0 0 0 .8 3h.2a1.8 1.8 0 0 1 0 3.6h-.2a1.8 1.8 0 0 0-.8 3Z"/></svg></a><div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<style>
.transaction-dialog{width:min(480px,calc(100vw - 32px));max-width:none;padding:0;border:1px solid var(--line);border-radius:16px;background:var(--surface);color:var(--ink);box-shadow:0 24px 80px rgb(22 53 47 / 25%)}
.transaction-dialog::backdrop{background:rgb(10 25 23 / 58%)}
.transaction-dialog-form{margin:0;padding:22px}
.transaction-dialog-header{display:flex;align-items:flex-start;justify-content:space-between;gap:16px;margin-bottom:14px}
.transaction-dialog-header h2{margin:0;font-size:20px}
.transaction-dialog-context{margin:0 0 16px;padding:12px 14px;border:1px solid var(--line);border-radius:10px;background:var(--canvas);color:var(--muted);font-size:13px;line-height:1.6}
.transaction-dialog-context strong{color:var(--ink)}
.transaction-dialog-field{display:grid;gap:7px;margin:0 0 16px;color:var(--muted);font-size:13px;font-weight:700}
.transaction-dialog-field input,.transaction-dialog-field textarea{font:inherit}
.transaction-confirm{display:flex;align-items:flex-start;gap:9px;margin:0 0 16px;color:var(--ink);font-size:13px;font-weight:650}
.transaction-confirm input{width:auto;accent-color:var(--danger)}
.transaction-dialog-actions{display:flex;justify-content:flex-end;gap:8px;margin-top:18px}
.transaction-dialog-actions .button{min-width:92px}
.transaction-dialog-actions .button-danger-solid{border-color:var(--danger);background:var(--danger);color:#fff}
.transaction-dialog-actions .button-danger-solid:hover{filter:brightness(.92)}
.transaction-account-meta{display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-top:8px}
.transaction-account-type{display:inline-flex;align-items:center;padding:3px 8px;border:1px solid #b8d7d1;border-radius:999px;background:#eaf5f2;color:#14514b;font-size:12px;font-weight:750}
.transaction-account-cell{display:grid;gap:4px}
.transaction-account-cell .transaction-account-type{width:max-content}
.transaction-location-label{color:var(--ink);font-weight:650}
.transaction-receipt{display:grid;gap:0;margin:0 0 16px;padding:12px 14px;border:1px solid var(--line);border-radius:10px;background:var(--canvas);font-size:13px}
.transaction-receipt-heading{display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:8px;color:var(--ink);font-weight:800}
.transaction-receipt-row{display:flex;justify-content:space-between;gap:16px;padding:5px 0;color:var(--muted)}
.transaction-receipt-row span:last-child{text-align:right;color:var(--ink);font-weight:650;overflow-wrap:anywhere}
.transaction-receipt-row.transaction-receipt-total{margin-top:5px;padding-top:10px;border-top:1px solid var(--line);font-size:15px}
.transaction-receipt-location{color:var(--primary)!important}
.transaction-receipt .transaction-account-type{margin:2px 0 8px}
.dashboard-metrics{grid-template-columns:repeat(auto-fit,minmax(180px,1fr))}
.amount-cell{display:grid;gap:2px}.amount-reversed{color:var(--danger);font-size:12px;font-weight:700;white-space:nowrap}
/* View switcher: Date / Month / Year */
.view-toolbar{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin:0 0 16px}
.view-switch{display:inline-flex;gap:6px;padding:4px;border:1px solid var(--line);border-radius:10px;background:#fff}
.view-tab{padding:7px 14px;border:0;border-radius:7px;background:transparent;color:var(--muted);font:inherit;font-size:13px;font-weight:700;white-space:nowrap;cursor:pointer}
.view-tab:hover{background:var(--canvas)}
.view-tab.active,.view-tab.active:hover{background:var(--primary);color:#fff}
.view-filters{display:flex;align-items:center;gap:10px;flex-wrap:wrap}
.view-date-field{display:flex;align-items:center;gap:8px;color:var(--muted);font-size:13px;font-weight:700}
.view-date-field input{width:auto;font:inherit}
.filter-chip{display:inline-flex;align-items:center;gap:8px;padding:5px 6px 5px 12px;border:1px solid #b8d7d1;border-radius:999px;background:#eaf5f2;color:#14514b;font-size:12px;font-weight:750}
.filter-chip-clear{padding:3px 9px;border:0;border-radius:999px;background:#fff;color:#14514b;font:inherit;font-size:12px;font-weight:750;cursor:pointer}
/* Proof trigger: stays one compact line inside the table cell */
.proof-trigger{width:auto;min-height:0;padding:6px 12px;line-height:1.2;font-size:13px;white-space:nowrap}
/* Proof modal */
.proof-dialog{width:min(820px,calc(100vw - 32px));overflow:hidden}
.proof-shell{display:flex;flex-direction:column;max-height:calc(100vh - 48px)}
.proof-header{display:flex;align-items:flex-start;justify-content:space-between;gap:16px;padding:18px 22px;border-bottom:1px solid var(--line)}
.proof-title h2{margin:0;font-size:19px}
.proof-title p{margin:4px 0 0;color:var(--muted);font-size:13px;overflow-wrap:anywhere}
.proof-close{display:grid;flex:0 0 auto;place-items:center;width:36px;height:36px;padding:0;border:1px solid var(--line);border-radius:50%;background:var(--surface);color:var(--ink);font-size:22px;line-height:1;cursor:pointer;transition:background .15s}
.proof-close:hover,.proof-close:focus-visible{background:var(--canvas)}
.proof-meta{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:12px;margin:0;padding:14px 22px;border-bottom:1px solid var(--line);background:var(--canvas)}
.proof-meta-item{display:grid;gap:3px;min-width:0}
.proof-meta-item span:first-child{color:var(--muted);font-size:11px;font-weight:750;letter-spacing:.04em;text-transform:uppercase}
.proof-meta-item span:last-child{color:var(--ink);font-size:14px;font-weight:700;overflow-wrap:anywhere}
.proof-stage{position:relative;display:grid;place-items:center;min-height:260px;max-height:60vh;overflow:auto;padding:16px;background:#0f1b19}
.proof-stage img{display:block;max-width:100%;max-height:calc(60vh - 32px);border-radius:8px;box-shadow:0 8px 28px rgb(0 0 0 / 40%);cursor:zoom-in}
.proof-stage img.zoomed{max-width:none;max-height:none;cursor:zoom-out}
.proof-stage iframe{display:block;width:100%;height:60vh;border:0;border-radius:8px;background:#fff}
.proof-spinner{width:34px;height:34px;border:3px solid rgb(255 255 255 / 25%);border-top-color:#fff;border-radius:50%;animation:proof-spin .8s linear infinite}
@keyframes proof-spin{to{transform:rotate(360deg)}}
.proof-message{margin:0;color:#d6e5e1;font-size:13px;text-align:center}
.proof-footer{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:14px 22px;border-top:1px solid var(--line)}
.proof-hint{color:var(--muted);font-size:12px}
.proof-footer-actions{display:flex;gap:8px;margin-left:auto}
.proof-footer-actions .button{display:inline-flex;align-items:center;justify-content:center;text-decoration:none;white-space:nowrap}
@media(max-width:520px){.proof-footer{flex-direction:column;align-items:stretch}.proof-footer-actions{flex-direction:column-reverse;margin-left:0}.proof-hint{text-align:center}}
@media(max-width:520px){.transaction-dialog-actions{flex-direction:column-reverse}.transaction-dialog-actions .button{width:100%}}
</style>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(()=>{'use strict';const tokenKey='ibs-token',token=sessionStorage.getItem(tokenKey),adminRoot=new URL('../',window.location.href),apiRoot=new URL('../api/',adminRoot),content=document.getElementById('ceo-content'),toast=document.getElementById('ceo-toast'),placeLookups=new Map();let timer;
function msg(text,error=false){toast.textContent=text;toast.classList.toggle('error',error);toast.hidden=false;clearTimeout(timer);timer=setTimeout(()=>toast.hidden=true,6000)}
async function request(path,options={}){const h=new Headers(options.headers||{});h.set('Accept','application/json');if(token)h.set('Authorization',`Bearer ${token}`);if(options.body&&!(options.body instanceof FormData)){h.set('Content-Type','application/json');options.body=JSON.stringify(options.body)}const r=await fetch(new URL(path,apiRoot),{...options,headers:h});let d;try{d=await r.json()}catch{throw new Error(`Unreadable server response (${r.status}).`)}if(!r.ok)throw new Error(d.message||d.error||`Request failed (${r.status}).`);return d}
function el(tag,text,className){const n=document.createElement(tag);if(text!==undefined)n.textContent=String(text);if(className)n.className=className;return n}function metric(title,value){const n=el('section',undefined,'card metric-card');n.append(el('strong',value),el('span',title));return n}function card(title,body){const s=el('section',undefined,'card');s.append(el('h3',title));if(body)s.append(body);return s}
function table(headers,rows){const wrap=el('div',undefined,'table-wrap'),t=document.createElement('table'),head=document.createElement('thead'),hr=document.createElement('tr');headers.forEach(h=>hr.append(el('th',h)));head.append(hr);const body=document.createElement('tbody');if(!rows.length){const tr=document.createElement('tr'),td=el('td','No records found.');td.colSpan=headers.length;tr.append(td);body.append(tr)}else rows.forEach(vs=>{const tr=document.createElement('tr');vs.forEach(v=>{const td=document.createElement('td');if(v instanceof Node)td.append(v);else td.textContent=v===null||v===undefined||v===''?'—':String(v);tr.append(td)});body.append(tr)});t.append(head,body);wrap.append(t);return wrap}
function action(label,callback,className='button button-soft'){const b=el('button',label,className);b.type='button';b.addEventListener('click',async()=>{b.disabled=true;try{await callback(b)}catch(e){msg(e.message,true)}finally{b.disabled=false}});return b}
function closeDialog(dialog,invoker){dialog.close();if(invoker instanceof HTMLElement){invoker.disabled=false;invoker.focus()}}
function accountTypeBadge(row){return el('span',row.account_type||'Unknown account type','transaction-account-type')}
function receiptRow(label,value,className=''){
const rowElement=el('div',undefined,`transaction-receipt-row ${className}`.trim());
rowElement.append(el('span',label),el('span',value));return rowElement
}
function formatTransactionTime(value){
if(!value)return '—';
const timestamp=new Date(`${String(value).replace(' ','T')}Z`);
if(Number.isNaN(timestamp.getTime()))return value;
return new Intl.DateTimeFormat('en-PH',{timeZone:'Asia/Manila',day:'numeric',month:'long',year:'numeric',hour:'numeric',minute:'2-digit'}).format(timestamp)
}
function topupReceipt(row){
const receipt=el('div',undefined,'transaction-receipt');
const heading=el('div',undefined,'transaction-receipt-heading');heading.append(el('span','Top-up receipt'),el('span',row.status,'badge'));receipt.append(heading);
receipt.append(accountTypeBadge(row));
receipt.append(
receiptRow('Order ID',row.reference),
receiptRow('Nickname',row.nickname),
receiptRow('Account ID',`#${row.user_id}`),
receiptRow('Email',row.email),
receiptRow('Item Name','Points top-up'),
receiptRow('Status',row.status),
receiptRow('Amount sent',`₱${row.amount}`),
receiptRow('Top-up deduction',`${row.points_deducted||'0.00'} pts`),
receiptRow('Transaction time',formatTransactionTime(row.created_at)),
receiptRow('Payment method',row.channel_name),
receiptRow('Send to',row.channel_account_number),
receiptRow('Current location',row.has_current_location?'Loading place…':'Not shared','transaction-receipt-location'),
receiptRow('Total',`₱${row.amount}`,'transaction-receipt-total')
);
return receipt
}
async function loadCurrentLocation(userId,label,showErrors=false){
const key=String(userId);
if(!placeLookups.has(key)){
placeLookups.set(key,request(`admin/topup/location.php?user_id=${encodeURIComponent(key)}`).then(result=>result.label||'Place unavailable').catch(error=>{placeLookups.delete(key);throw error}))
}
try{
label.textContent=await placeLookups.get(key);
}catch(error){
label.textContent='Place unavailable';
if(showErrors)msg(`Could not load the current place. ${error.message}`,true)
}
}
const locationObserver=typeof IntersectionObserver==='undefined'?null:new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){locationObserver.unobserve(entry.target);loadCurrentLocation(entry.target.dataset.userId,entry.target)}}),{rootMargin:'120px'});
function topupAccountCell(row){const cell=el('div',undefined,'transaction-account-cell');cell.append(el('span',`${row.nickname} · ${row.email}`),accountTypeBadge(row));return cell}
function openProofDialog(row,invoker){return new Promise(resolve=>{
const proofUrl=new URL(row.proof_path,apiRoot).toString(),isPdf=/\.pdf($|[?#])/i.test(String(row.proof_path));
const dialog=el('dialog',undefined,'transaction-dialog proof-dialog');dialog.setAttribute('aria-labelledby','transaction-proof-title');
const shell=el('div',undefined,'proof-shell');
const header=el('div',undefined,'proof-header'),title=el('div',undefined,'proof-title'),heading=el('h2','Payment proof');heading.id='transaction-proof-title';title.append(heading,el('p',row.reference));
const closeX=el('button','×','proof-close');closeX.type='button';closeX.setAttribute('aria-label','Close proof');header.append(title,closeX);
const meta=el('div',undefined,'proof-meta');
[['Account',row.nickname],['Amount',`₱${row.amount}`],['Channel',row.channel_name],['Status',row.status]].forEach(([label,value])=>{const item=el('div',undefined,'proof-meta-item');item.append(el('span',label),el('span',value||'—'));meta.append(item)});
const stage=el('div',undefined,'proof-stage');stage.append(el('div',undefined,'proof-spinner'));
if(isPdf){const frame=document.createElement('iframe');frame.title=`Payment proof for ${row.reference}`;frame.addEventListener('load',()=>stage.replaceChildren(frame),{once:true});frame.style.display='none';stage.append(frame);frame.src=proofUrl}
else{const img=document.createElement('img');img.alt=`Payment proof for ${row.reference}`;img.addEventListener('load',()=>stage.replaceChildren(img),{once:true});img.addEventListener('error',()=>stage.replaceChildren(el('p','The proof could not be displayed. Try opening it in a new tab.','proof-message')),{once:true});img.addEventListener('click',()=>img.classList.toggle('zoomed'));img.src=proofUrl}
const footer=el('div',undefined,'proof-footer');footer.append(el('span',isPdf?'':'Click the image to zoom in or out.','proof-hint'));
const actions=el('div',undefined,'proof-footer-actions'),openLink=el('a','Open in new tab','button button-soft'),closeBtn=el('button','Close','button button-primary');openLink.href=proofUrl;openLink.target='_blank';openLink.rel='noopener noreferrer';closeBtn.type='button';actions.append(openLink,closeBtn);footer.append(actions);
shell.append(header,meta,stage,footer);dialog.append(shell);document.body.append(dialog);
closeX.addEventListener('click',()=>dialog.close());closeBtn.addEventListener('click',()=>dialog.close());
dialog.addEventListener('click',event=>{if(event.target===dialog)dialog.close()});
dialog.addEventListener('close',()=>{dialog.remove();if(invoker instanceof HTMLElement)invoker.focus();resolve()});
dialog.showModal();closeBtn.focus()
})}
function openCompleteDialog(row,invoker){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'transaction-dialog');dialog.setAttribute('aria-labelledby','transaction-complete-title');dialog.setAttribute('aria-describedby','transaction-complete-context');
const form=el('form',undefined,'transaction-dialog-form');form.noValidate=false;
const header=el('div',undefined,'transaction-dialog-header'),heading=el('h2','Complete top-up','');heading.id='transaction-complete-title';header.append(heading);
const context=el('div');context.id='transaction-complete-context';const receipt=topupReceipt(row);context.append(receipt);const locationLabel=receipt.querySelector('.transaction-receipt-location span:last-child');if(Number(row.has_current_location))loadCurrentLocation(row.user_id,locationLabel,true);
const field=el('label',undefined,'transaction-dialog-field');field.append(document.createTextNode('Points awarded'));const input=el('input');input.type='number';input.name='amount';input.required=true;input.min='0.01';input.step='0.01';input.inputMode='decimal';input.value=String(row.points_awarded||row.amount);input.setAttribute('aria-describedby','transaction-complete-help');field.append(input,el('span','Enter the positive points amount to credit.','muted'));field.querySelector('.muted').id='transaction-complete-help';
const actions=el('div',undefined,'transaction-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Complete','button button-primary');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(header,context,field,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);
dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});
dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{const response=await request('admin/topup/decide.php',{method:'POST',body:{request_id:Number(row.id),decision:'complete',amount:input.value}});settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg(`Top-up completed. ${response.request.points_amount} points credited.`);await load()}catch(e){msg(e.message,true);submit.disabled=false;cancel.disabled=false;settled=false}});
dialog.showModal();input.focus();input.select()
})}
function openRevertDialog(row,invoker){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'transaction-dialog');dialog.setAttribute('aria-labelledby','transaction-revert-title');dialog.setAttribute('aria-describedby','transaction-revert-context');
const form=el('form',undefined,'transaction-dialog-form');
const header=el('div',undefined,'transaction-dialog-header'),heading=el('h2','Reverse top-up points','');heading.id='transaction-revert-title';header.append(heading);
const context=el('div');context.id='transaction-revert-context';const receipt=topupReceipt(row);context.append(receipt);const locationLabel=receipt.querySelector('.transaction-receipt-location span:last-child');if(Number(row.has_current_location))loadCurrentLocation(row.user_id,locationLabel,true);
context.append(el('p',`This will debit ${row.points_amount} points from this account.`,'transaction-dialog-context'));
const confirm=el('label',undefined,'transaction-confirm'),checkbox=document.createElement('input');checkbox.type='checkbox';checkbox.required=true;confirm.append(checkbox,document.createTextNode(`I confirm reversing the points for ${row.reference}.`));
const field=el('label',undefined,'transaction-dialog-field');field.append(document.createTextNode('Reason (optional)'));const reason=el('textarea');reason.name='note';reason.rows=3;reason.maxLength=255;reason.value='Reverted by administrator';reason.setAttribute('aria-describedby','transaction-revert-help');field.append(reason,el('span','Maximum 255 characters.','muted'));field.querySelector('.muted').id='transaction-revert-help';
const actions=el('div',undefined,'transaction-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Reverse points','button button-danger-solid');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(header,context,confirm,field,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);
dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});
dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{const response=await request('admin/points/revert.php',{method:'POST',body:{transaction_id:Number(row.point_transaction_id),note:reason.value}});settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg(`Top-up points reversed. New balance: ${response.balance}.`);await load()}catch(e){msg(e.message,true);submit.disabled=false;cancel.disabled=false;settled=false}});
dialog.showModal();checkbox.focus()
})}
function openRejectDialog(row,invoker){return new Promise(resolve=>{
const dialog=el('dialog',undefined,'transaction-dialog');dialog.setAttribute('aria-labelledby','transaction-reject-title');dialog.setAttribute('aria-describedby','transaction-reject-context');
const form=el('form',undefined,'transaction-dialog-form');
const header=el('div',undefined,'transaction-dialog-header'),heading=el('h2','Reject top-up','');heading.id='transaction-reject-title';header.append(heading);
const context=el('div');context.id='transaction-reject-context';const receipt=topupReceipt(row);context.append(receipt);const locationLabel=receipt.querySelector('.transaction-receipt-location span:last-child');if(Number(row.has_current_location))loadCurrentLocation(row.user_id,locationLabel,true);
const confirm=el('label',undefined,'transaction-confirm'),checkbox=document.createElement('input');checkbox.type='checkbox';checkbox.required=true;confirm.append(checkbox,document.createTextNode(`I confirm rejection of ${row.reference}.`));
const field=el('label',undefined,'transaction-dialog-field');field.append(document.createTextNode('Reason (optional)'));const reason=el('textarea');reason.name='note';reason.rows=3;reason.maxLength=255;reason.value='Rejected by administrator';reason.setAttribute('aria-describedby','transaction-reject-help');field.append(reason,el('span','Maximum 255 characters.','muted'));field.querySelector('.muted').id='transaction-reject-help';
const actions=el('div',undefined,'transaction-dialog-actions'),cancel=el('button','Cancel','button button-quiet'),submit=el('button','Reject','button button-danger-solid');cancel.type='button';submit.type='submit';actions.append(cancel,submit);form.append(header,context,confirm,field,actions);dialog.append(form);document.body.append(dialog);
let settled=false;const finish=()=>{if(settled)return;settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true})};
cancel.addEventListener('click',finish);
dialog.addEventListener('cancel',event=>{event.preventDefault();finish()});
dialog.addEventListener('close',()=>{if(!settled){settled=true;dialog.remove();resolve()}});
form.addEventListener('submit',async event=>{event.preventDefault();if(!form.reportValidity())return;submit.disabled=true;cancel.disabled=true;try{await request('admin/topup/decide.php',{method:'POST',body:{request_id:Number(row.id),decision:'reject',note:reason.value}});settled=true;closeDialog(dialog,invoker);dialog.addEventListener('close',()=>{dialog.remove();resolve()}, {once:true});msg('Top-up rejected.');await load()}catch(e){msg(e.message,true);submit.disabled=false;cancel.disabled=false;settled=false}});
dialog.showModal();checkbox.focus()
})}
const views=['Date','Month','Year'],periodPattern=/^\d{4}(-\d{2}(-\d{2})?)?$/,state={view:'Date',period:''};let allRows=[];
(()=>{const params=new URLSearchParams(window.location.search),view=params.get('view'),period=params.get('period')||'';if(views.includes(view))state.view=view;if(state.view!=='Year'&&periodPattern.test(period))state.period=period})();
function syncUrl(){const url=new URL(window.location.href);url.searchParams.set('view',state.view);if(state.period)url.searchParams.set('period',state.period);else url.searchParams.delete('period');window.history.replaceState(null,'',url)}
function setView(view,period=''){state.view=view;state.period=period;syncUrl();render()}
const dayKey=row=>String(row.created_at||'').slice(0,10);
const money=value=>Number(value||0).toLocaleString('en-PH',{minimumFractionDigits:2,maximumFractionDigits:2});
function periodLabel(key){
let date,options;
if(/^\d{4}$/.test(key))return key;
if(/^\d{4}-\d{2}$/.test(key)){date=new Date(`${key}-01T00:00:00Z`);options={month:'long',year:'numeric'}}
else if(/^\d{4}-\d{2}-\d{2}$/.test(key)){date=new Date(`${key}T00:00:00Z`);options={day:'numeric',month:'long',year:'numeric'}}
else return 'Unknown date';
return Number.isNaN(date.getTime())?key:new Intl.DateTimeFormat('en-PH',{timeZone:'UTC',...options}).format(date)
}
function viewToolbar(){
const bar=el('div',undefined,'view-toolbar'),tabs=el('div',undefined,'view-switch');tabs.setAttribute('role','group');tabs.setAttribute('aria-label','Transaction views');
views.forEach(view=>{const tab=el('button',`${view} View`,`view-tab${view===state.view?' active':''}`);tab.type='button';tab.setAttribute('aria-pressed',String(view===state.view));tab.addEventListener('click',()=>setView(view));tabs.append(tab)});
const filters=el('div',undefined,'view-filters');
if(state.view==='Date'){const label=el('label',undefined,'view-date-field'),input=document.createElement('input');label.append(document.createTextNode('Date'));input.type='date';input.value=state.period.length===10?state.period:'';input.addEventListener('change',()=>{state.period=input.value;syncUrl();render()});label.append(input);filters.append(label)}
if(state.period){const chip=el('span',undefined,'filter-chip'),clear=el('button','Clear','filter-chip-clear');chip.append(document.createTextNode(`Showing ${periodLabel(state.period)}`));clear.type='button';clear.addEventListener('click',()=>setView(state.view));chip.append(clear);filters.append(chip)}
bar.append(tabs,filters);return bar
}
function detailRows(rows){return rows.map(row=>{const actions=el('div',undefined,'row-actions');if(row.status==='Pending'){actions.append(action('Complete',invoker=>openCompleteDialog(row,invoker),'button button-primary'));actions.append(action('Reject',invoker=>openRejectDialog(row,invoker),'button button-danger'))}else if(row.status==='Completed'&&row.point_transaction_id&&!Number(row.points_reverted)){actions.append(action('Reverse points',invoker=>openRevertDialog(row,invoker),'button button-danger'))}else if(row.status==='Completed'&&Number(row.points_reverted)){actions.append(el('span','Reversed','badge'))}const proof=row.proof_path?action('View proof',invoker=>openProofDialog(row,invoker),'button button-soft proof-trigger'):'—';return[row.reference,topupAccountCell(row),rowAmountCell(row),row.points_amount??'—',row.channel_name,proof,row.status,row.created_at,actions]})}
const blankTotals=()=>({requests:0,pending:0,completed:0,reversed:0,rejected:0,gross:0,reversedAmount:0,points:0});
function tally(t,row){
t.requests++;const amount=Number(row.amount||0);
if(row.status==='Pending')t.pending++;
else if(row.status==='Rejected')t.rejected++;
else if(row.status==='Completed'){t.gross+=amount;if(Number(row.points_reverted)){t.reversed++;t.reversedAmount+=amount}else{t.completed++;t.points+=Number(row.points_amount||0)}}
}
const netAmount=t=>t.gross-t.reversedAmount;
function amountCell(amount,reversed,bold=false){const cell=el('div',undefined,'amount-cell');cell.append(bold?el('strong',`₱${money(amount)}`):el('span',`₱${money(amount)}`));if(reversed>0)cell.append(el('small',`₱${money(reversed)} reversed`,'amount-reversed'));return cell}
function rowAmountCell(row){const reversed=row.status==='Completed'&&Number(row.points_reverted);const cell=el('div',undefined,'amount-cell');cell.append(el('span',row.amount));if(reversed)cell.append(el('small','Reversed','amount-reversed'));return cell}
function summaryTable(rows,view){
const length=view==='Month'?7:4,groups=new Map(),total=blankTotals();
rows.forEach(row=>{const key=dayKey(row).slice(0,length)||'Unknown',g=groups.get(key)||blankTotals();tally(g,row);tally(total,row);groups.set(key,g)});
const line=(label,g,drill,bold=false)=>{const text=v=>bold?el('strong',v):v;return[text(label),text(g.requests),text(g.pending),text(g.completed),text(g.reversed),text(g.rejected),amountCell(g.gross,g.reversedAmount,bold),text(`₱${money(g.reversedAmount)}`),text(`₱${money(netAmount(g))}`),text(money(g.points)),drill]};
const body=[...groups.entries()].sort((a,b)=>b[0].localeCompare(a[0])).map(([key,g])=>line(periodLabel(key),g,key.length===length?action(view==='Month'?'View days':'View months',()=>setView(view==='Month'?'Date':'Month',key)):'—'));
if(body.length)body.push(line('Total',total,'—',true));
return table([view==='Month'?'Month':'Year','Requests','Pending','Completed','Reversed','Rejected','Completed amount','Reversed amount','Net total','Net points credited','Details'],body)
}
function render(){
const rows=state.period?allRows.filter(row=>dayKey(row).startsWith(state.period)):allRows,totals=blankTotals(),counts=el('div',undefined,'dashboard-metrics');
rows.forEach(row=>tally(totals,row));
counts.append(metric('Waiting for review',totals.pending),metric('Completed',totals.completed),metric(`Reversed · ₱${money(totals.reversedAmount)}`,totals.reversed),metric('Rejected',totals.rejected),metric(`Net total · ₱${money(totals.gross)} − ₱${money(totals.reversedAmount)} reversed`,`₱${money(netAmount(totals))}`));
const titles={Date:'Top-up requests',Month:'Monthly summary',Year:'Yearly summary'};
const body=state.view==='Date'?table(['Reference','Account','Amount','Points credited','Receive account','Proof','Status','Sent at','Actions'],detailRows(rows)):summaryTable(rows,state.view);
content.replaceChildren(viewToolbar(),counts,card(titles[state.view],body))
}
async function load(){const result=await request('admin/topup/requests.php');allRows=result.requests;render()}
document.getElementById('ceo-sign-out').addEventListener('click',async()=>{try{if(token)await request('auth/logout.php',{method:'POST'})}catch(error){msg(`Session revoke failed. ${error.message}`,true)}finally{sessionStorage.removeItem(tokenKey);window.location.assign(adminRoot)}});if(!token){window.location.replace(adminRoot);return}request('auth/me.php').then(async r=>{if(r.user.role!== 'CEO'){const dirs={AXMA:'AXMA',AEX:'EXA',NAV:'NAV',BCS:'BCS',BNK:'BNK'};sessionStorage.removeItem(tokenKey);window.location.replace(dirs[r.user.role]?new URL(`${dirs[r.user.role]}/dashboard`,adminRoot):adminRoot);return}document.getElementById('ceo-user').textContent=`${r.user.first_name} ${r.user.last_name}`;await load()}).catch(e=>{sessionStorage.removeItem(tokenKey);msg(e.message,true);window.location.replace(adminRoot)});
})();</script></body></html>