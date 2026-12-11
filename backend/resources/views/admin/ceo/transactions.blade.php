<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{{ $pageTitle }}</title><link rel="stylesheet" href="{{ $assetPrefix }}admin.css"><style>.navigation-link{display:block;padding:7px 9px;border:1px solid var(--line);border-radius:8px;background:#fff;color:var(--muted);font-size:13px;font-weight:700;text-decoration:none}.navigation-link.active{border-color:var(--primary);background:var(--primary);color:#fff}.ceo-toast{position:fixed;z-index:50;right:18px;bottom:18px;padding:14px 18px;border-radius:10px;background:var(--primary-dark);color:#fff}.ceo-toast.error{background:var(--danger)}.row-actions{display:flex;gap:6px;flex-wrap:wrap}.topbar{position:sticky;top:0;z-index:60;background:var(--canvas)}.navigation{position:sticky;top:82px;align-self:start;max-height:calc(100vh - 100px);overflow-y:auto;z-index:50}.ceo-setter-shortcut{position:fixed;right:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;border:0;border-radius:50%;background:var(--primary);color:#fff;box-shadow:0 8px 24px rgb(22 53 47 / 28%);text-decoration:none}.ceo-setter-shortcut:hover,.ceo-setter-shortcut:focus-visible{background:var(--primary-dark);color:#fff;transform:translateY(-2px)}.ceo-setter-shortcut svg{width:25px;height:25px}@media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;background:var(--canvas)}.navigation-link{flex:0 0 auto}}</style></head>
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
async function load(){const result=await request('admin/topup/requests.php'),pending=result.requests.filter(r=>r.status==='Pending'),counts=el('div',undefined,'dashboard-metrics');counts.append(metric('Waiting for review',pending.length),metric('Completed',result.requests.filter(r=>r.status==='Completed').length),metric('Rejected',result.requests.filter(r=>r.status==='Rejected').length));
const rows=result.requests.map(row=>{const actions=el('div',undefined,'row-actions');if(row.status==='Pending'){actions.append(action('Complete',invoker=>openCompleteDialog(row,invoker),'button button-primary'));actions.append(action('Reject',invoker=>openRejectDialog(row,invoker),'button button-danger'))}else if(row.status==='Completed'&&row.point_transaction_id&&!Number(row.points_reverted)){actions.append(action('Reverse points',invoker=>openRevertDialog(row,invoker),'button button-danger'))}else if(row.status==='Completed'&&Number(row.points_reverted)){actions.append(el('span','Reversed','badge'))}const proof=row.proof_path?el('a','View proof'): '—';if(proof instanceof HTMLAnchorElement){proof.href=new URL(row.proof_path,apiRoot).toString();proof.target='_blank';proof.rel='noopener noreferrer'}return[row.reference,topupAccountCell(row),row.amount,row.points_amount??'—',row.channel_name,proof,row.status,row.created_at,actions]});
content.replaceChildren(counts,card('Top-up requests',table(['Reference','Account','Amount','Points credited','Receive account','Proof','Status','Sent at','Actions'],rows)))}
document.getElementById('ceo-sign-out').addEventListener('click',async()=>{try{if(token)await request('auth/logout.php',{method:'POST'})}catch(error){msg(`Session revoke failed. ${error.message}`,true)}finally{sessionStorage.removeItem(tokenKey);window.location.assign(adminRoot)}});if(!token){window.location.replace(adminRoot);return}request('auth/me.php').then(async r=>{if(r.user.role!== 'CEO'){const dirs={AXMA:'AXMA',AEX:'EXA',NAV:'NAV',BCS:'BCS',BNK:'BNK'};sessionStorage.removeItem(tokenKey);window.location.replace(dirs[r.user.role]?new URL(`${dirs[r.user.role]}/dashboard`,adminRoot):adminRoot);return}document.getElementById('ceo-user').textContent=`${r.user.first_name} ${r.user.last_name}`;await load()}).catch(e=>{sessionStorage.removeItem(tokenKey);msg(e.message,true);window.location.replace(adminRoot)});
})();</script></body></html>