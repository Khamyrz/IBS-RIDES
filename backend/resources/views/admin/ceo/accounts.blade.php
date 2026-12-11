<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $pageTitle }}</title>
    <link rel="stylesheet" href="{{ $assetPrefix }}admin.css">
    <style>
        .navigation-link{display:block;padding:7px 9px;border:1px solid var(--line);border-radius:8px;background:#fff;color:var(--muted);font-size:13px;font-weight:700;text-decoration:none}
        .navigation-link:hover,.navigation-link:focus-visible{border-color:var(--primary);color:var(--primary)}
        .navigation-link.active{border-color:var(--primary);background:var(--primary);color:#fff}
        .row-actions{display:flex;flex-wrap:wrap;gap:6px}.ceo-status-form{display:flex;gap:6px;align-items:center}
        .ceo-toast{position:fixed;z-index:50;right:18px;bottom:18px;max-width:min(460px,calc(100vw - 36px));padding:14px 18px;border-radius:10px;background:var(--primary-dark);color:#fff}
        .ceo-toast.error{background:var(--danger)}
        .topbar{position:sticky;top:0;z-index:60;background:var(--canvas)}
        .navigation{position:sticky;top:82px;align-self:start;max-height:calc(100vh - 100px);overflow-y:auto;z-index:50}
        .ceo-setter-shortcut{position:fixed;right:20px;bottom:20px;z-index:80;display:grid;width:52px;height:52px;place-items:center;border:0;border-radius:50%;background:var(--primary);color:#fff;box-shadow:0 8px 24px rgb(22 53 47 / 28%);text-decoration:none}
        .ceo-setter-shortcut:hover,.ceo-setter-shortcut:focus-visible{background:var(--primary-dark);color:#fff;transform:translateY(-2px)}
        .ceo-setter-shortcut svg{width:25px;height:25px}
        .ceo-rider-fields{display:contents}.ceo-rider-fields[hidden]{display:none}
        .account-grid{display:grid;gap:12px}.account-grid-toolbar,.account-grid-footer{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
        .account-grid-toolbar label{display:flex;align-items:center;gap:8px}.account-grid-toolbar select{width:auto;min-width:76px;padding:7px 9px}
        .account-grid-search{display:flex;align-items:center;gap:8px}.account-grid-search input{width:min(280px,62vw);padding:8px 10px}
        .ceo-create-account-button{justify-self:start;width:auto;min-height:36px;padding:7px 12px}
        #ceo-content>.card{padding:14px}
        .account-table{width:100%;min-width:900px;table-layout:fixed;font-size:11px;font-variant-numeric:tabular-nums}
        .account-table th{padding:6px 5px;background:#edf3f1;font-size:9px;white-space:normal;overflow-wrap:anywhere}
        .account-table td{padding:6px 5px;overflow-wrap:anywhere}
        .account-table th:nth-child(1){width:3%}.account-table th:nth-child(2){width:6%}.account-table th:nth-child(3){width:10%}
        .account-table th:nth-child(4){width:12%}.account-table th:nth-child(5){width:5%}.account-table th:nth-child(6){width:7%}
        .account-table th:nth-child(7){width:7%}.account-table th:nth-child(8){width:12%}.account-table th:nth-child(9){width:12%}
        .account-table th:nth-child(10){width:11%}.account-table th:nth-child(11){width:15%}
        .account-table tbody tr:nth-child(even){background:#f7faf9}.account-table tbody tr:hover{background:#edf5f2}
        .account-table .row-actions{gap:4px}.account-table .row-actions .button{min-height:28px;padding:4px 6px;font-size:10px}
        .account-table .ceo-status-form{flex-wrap:wrap;gap:4px}
        .account-table .ceo-status-form select{width:78px;min-width:0;padding:5px 4px;font-size:10px}
        .account-sort{padding:0;border:0;background:transparent;color:inherit;font-size:inherit;font-weight:800;letter-spacing:inherit;text-transform:inherit}
        .account-sort:focus-visible,.account-page-button:focus-visible{outline:3px solid rgb(18 75 72 / 28%);outline-offset:3px}
        .account-password-state{color:var(--primary-dark);font-size:12px;font-weight:700;white-space:nowrap}
        .account-grid-count{margin:0;color:var(--muted);font-size:13px}.account-pagination{display:flex;gap:6px}.account-pagination .button{min-height:34px;padding:6px 11px}
        .account-pagination .button:disabled{cursor:not-allowed;opacity:.5}
        #ceo-password-dialog{width:min(480px,calc(100vw - 32px));max-height:90vh}
        .password-reset-form{display:grid;gap:14px}.password-reset-form p{margin:0}
        @media(max-width:760px){.account-grid-toolbar{align-items:stretch}.account-grid-search{width:100%}.account-grid-search input{width:100%}.account-grid-toolbar label{justify-content:space-between}}
        @media(max-width:760px){#workspace{grid-template-columns:1fr;grid-template-areas:"header" "nav" "main"}.topbar{top:0}.navigation{position:sticky;top:70px;flex-direction:row;max-height:none;overflow-x:auto;overflow-y:hidden;border-right:0;border-bottom:1px solid var(--line);padding:0 0 12px;background:var(--canvas)}.navigation-link{flex:0 0 auto}}
    </style>
</head>
<body>
<div class="shell">
<header class="topbar">
    <a class="brand" href="{{ $assetPrefix }}index"><span class="brand-mark">IBS</span><span>IBS-RIDES<small>Administration portal</small></span></a>
    <div class="account-area"><span id="ceo-user">Loading account…</span><span class="badge">CEO</span><button class="button button-quiet" id="ceo-sign-out" type="button">Sign out</button></div>
</header>
<main id="workspace">
    <section class="welcome-row"><div><p class="eyebrow">CEO portal</p><h1>Accounts</h1></div></section>
    <nav class="navigation" aria-label="CEO pages">
        <a class="navigation-link" href="../CEO/dashboard">Dashboard</a><a class="navigation-link active" href="../CEO/accounts">Accounts</a>
        <a class="navigation-link" href="../CEO/reports">Reports</a><a class="navigation-link" href="../CEO/setter">Setter</a>
        <a class="navigation-link" href="../CEO/top-up">Top-up</a><a class="navigation-link" href="../CEO/transactions">Transactions</a>
    </nav>
    <section id="ceo-content" class="module-content" aria-live="polite"><p class="empty">Checking your CEO session…</p></section>
</main>
</div>
<a class="ceo-setter-shortcut" href="../CEO/setter" aria-label="Open Setter" title="Setter"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 8.5a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7Z"/><path d="m19.4 15 .1.1a1.8 1.8 0 0 1-2.5 2.5l-.1-.1a1.8 1.8 0 0 0-3 .8v.2a1.8 1.8 0 0 1-3.6 0v-.2a1.8 1.8 0 0 0-3-.8l-.1.1a1.8 1.8 0 0 1-2.5-2.5l.1-.1a1.8 1.8 0 0 0-.8-3h-.2a1.8 1.8 0 0 1 0-3.6h.2a1.8 1.8 0 0 0 .8-3l-.1-.1a1.8 1.8 0 0 1 2.5-2.5l.1.1a1.8 1.8 0 0 0 3-.8v-.2a1.8 1.8 0 0 1 3.6 0v.2a1.8 1.8 0 0 0 3 .8l.1-.1a1.8 1.8 0 0 1 2.5 2.5l-.1.1a1.8 1.8 0 0 0 .8 3h.2a1.8 1.8 0 0 1 0 3.6h-.2a1.8 1.8 0 0 0-.8 3Z"/></svg></a>
<dialog class="account-create-dialog" id="ceo-account-dialog" aria-labelledby="ceo-account-title">
    <div class="account-create-header"><h2 id="ceo-account-title">Create account</h2><button class="button button-quiet" id="ceo-close-account" type="button">Close</button></div>
    <form id="ceo-account-form" class="ceo-dialog-form">
        <p class="muted account-guidance">CEO administrators can create AXMA, AEX, NAV, BCS, BNK, Rider, and Commuter accounts.</p>
        <div class="form-grid">
            <label>Account type<select name="role" required><option value="AXMA">AXMA</option><option value="AEX">AEX</option><option value="NAV">NAV</option><option value="BCS">BCS Admin</option><option value="BNK">BNK Admin</option><option value="CLP">Rider</option><option value="CLB">Commuter</option></select></label>
            <label id="ceo-unit-field" hidden>Organizational unit<select name="organizational_unit_id" disabled required><option value="">Choose an active unit</option></select></label>
            <label>Email<input name="email" type="email" maxlength="190" required></label><label>First name<input name="first_name" maxlength="80" required></label>
            <label>Last name<input name="last_name" maxlength="80" required></label><label>Phone (optional)<input name="phone" type="tel" maxlength="32"></label>
            <label>Initial password (12–200 characters)<input name="password" type="password" minlength="12" maxlength="200" required></label>
            <label>Confirm password<input name="password_confirm" type="password" minlength="12" maxlength="200" required></label>
        </div>
        <div class="form-grid ceo-rider-fields" id="ceo-rider-fields" hidden>
            <label>Profile photo (JPEG, PNG, or WebP; max 2 MB)<input name="photo" type="file" accept="image/jpeg,image/png,image/webp" disabled></label>
            <label>Middle name<input name="middle_name" maxlength="80" disabled></label><label>Birthdate<input name="birthdate" type="date" disabled></label>
            <label>Address<input name="address" maxlength="255" disabled></label><label>Mobile number (11 digits)<input name="rider_phone" type="tel" inputmode="numeric" pattern="[0-9]{11}" maxlength="11" disabled></label>
            <label>Service area<select name="service_area_id" disabled><option value="">No service area selected</option></select></label>
            <label>Vehicle type<select name="vehicle_type" disabled required><option value="">Choose a vehicle type</option></select></label>
            <label>Vehicle brand<input name="vehicle_make" maxlength="80" disabled></label><label>Vehicle model<input name="vehicle_model" maxlength="80" disabled></label>
            <label>Year model<input name="year_model" type="number" min="1900" max="2100" disabled></label><label>Plate number<input name="plate_number" maxlength="32" disabled></label>
            <label>Registration valid until<input name="registration_valid_until" type="date" disabled></label><label>Driver license number<input name="drivers_license_number" maxlength="80" disabled></label>
            <label>Vehicle serial number<input name="serial_number" maxlength="80" disabled></label>
        </div>
        <div class="form-actions"><button class="button button-primary" type="submit">Create account</button></div>
    </form>
</dialog>
<dialog class="account-create-dialog" id="ceo-password-dialog" aria-labelledby="ceo-password-title">
    <div class="account-create-header"><h2 id="ceo-password-title">Reset account password</h2><button class="button button-quiet" id="ceo-close-password" type="button">Close</button></div>
    <form id="ceo-password-form" class="password-reset-form">
        <p class="muted" id="ceo-password-target"></p>
        <p class="muted">Enter a new password. Existing passwords are protected and cannot be viewed. Saving will sign this account out of all active sessions.</p>
        <label>New password (12–200 characters)<input name="password" type="password" minlength="12" maxlength="200" autocomplete="new-password" required></label>
        <label>Confirm new password<input name="password_confirm" type="password" minlength="12" maxlength="200" autocomplete="new-password" required></label>
        <div class="form-actions"><button class="button button-primary" type="submit">Reset password</button></div>
    </form>
</dialog>
<div class="ceo-toast" id="ceo-toast" role="status" hidden></div>
<script nonce="{{ request()->attributes->get('cspNonce') }}">
(() => {
 'use strict';
 const tokenKey='ibs-token', token=sessionStorage.getItem(tokenKey);
 const adminRoot=new URL('../',window.location.href), apiRoot=new URL('../api/',adminRoot);
 const content=document.getElementById('ceo-content'), toast=document.getElementById('ceo-toast');
 const dialog=document.getElementById('ceo-account-dialog'), form=document.getElementById('ceo-account-form');
 const riderFields=document.getElementById('ceo-rider-fields');
 const passwordDialog=document.getElementById('ceo-password-dialog'),passwordForm=document.getElementById('ceo-password-form');
 let toastTimer,accountData=[],accountPage=1,accountPageSize=25,accountSearch='',accountSort={key:'created_at',direction:'desc'};
 function showMessage(message,isError=false){toast.textContent=message;toast.classList.toggle('error',isError);toast.hidden=false;clearTimeout(toastTimer);toastTimer=setTimeout(()=>{toast.hidden=true},6000)}
 async function request(path,options={}){const headers=new Headers(options.headers||{});headers.set('Accept','application/json');if(token)headers.set('Authorization',`Bearer ${token}`);if(options.body&&!(options.body instanceof FormData)){headers.set('Content-Type','application/json');options.body=JSON.stringify(options.body)}const response=await fetch(new URL(path,apiRoot),{...options,headers});let result;try{result=await response.json()}catch{throw new Error(`Unreadable server response (${response.status}).`)}if(!response.ok)throw new Error(result.message||result.error||`Request failed (${response.status}).`);return result}
 function element(tag,text,className){const node=document.createElement(tag);if(text!==undefined&&text!==null)node.textContent=String(text);if(className)node.className=className;return node}
 function table(headers,rows){const wrap=element('div',undefined,'table-wrap'), t=document.createElement('table'), thead=document.createElement('thead'), tr=document.createElement('tr');headers.forEach(h=>tr.append(element('th',h)));thead.append(tr);const tbody=document.createElement('tbody');if(!rows.length){const r=document.createElement('tr'),c=element('td','No records found.');c.colSpan=headers.length;r.append(c);tbody.append(r)}else rows.forEach(values=>{const r=document.createElement('tr');values.forEach(v=>{const c=document.createElement('td');if(v instanceof Node)c.append(v); else c.textContent=v===null||v===undefined||v===''?'—':String(v);r.append(c)});tbody.append(r)});t.append(thead,tbody);wrap.append(t);return wrap}
 function card(title,body){const s=element('section',undefined,'card');s.append(element('h3',title));if(body)s.append(body);return s}
 function actionButton(label,callback,className='button button-soft'){const b=element('button',label,className);b.type='button';b.addEventListener('click',async()=>{b.disabled=true;try{await callback()}catch(e){showMessage(e.message,true)}finally{b.disabled=false}});return b}
 function accountValue(account,key){switch(key){case'id':return Number(account.id);case'name':return`${account.first_name||''} ${account.last_name||''}`.trim();case'email':return account.email||'';case'role':return account.role||'';case'status':return account.status||'';case'unit':return account.organizational_unit_id?`Unit ${account.organizational_unit_id}`:'';case'creator':return account.creator?`${account.creator.first_name} ${account.creator.last_name} (${account.creator.role})`:'';case'approval':return account.approver?`Approved by ${account.approver.first_name} ${account.approver.last_name}`:(account.approved?'Approved':'Pending');default:return account.created_at||''}}
 function renderAccountGrid(accounts){
  accountData=accounts;
  const root=element('div',undefined,'account-grid'),toolbar=element('div',undefined,'account-grid-toolbar'),sizeLabel=element('label','Show'),size=document.createElement('select');
  size.setAttribute('aria-label','Accounts per page');[10,25,50,100].forEach(value=>{const option=element('option',value);option.value=value;size.append(option)});size.value=String(accountPageSize);size.addEventListener('change',()=>{accountPageSize=Number(size.value);accountPage=1;refreshAccountGrid()});
  sizeLabel.append(size,element('span','entries'));
  const searchWrap=element('label','Search:','account-grid-search'),search=document.createElement('input');search.type='search';search.placeholder='Name, email, role, status…';search.value=accountSearch;search.setAttribute('aria-label','Search accounts');search.addEventListener('input',()=>{accountSearch=search.value;accountPage=1;const cursor=search.selectionStart;refreshAccountGrid(true,cursor)});searchWrap.append(search);toolbar.append(sizeLabel,searchWrap);
  const query=accountSearch.trim().toLocaleLowerCase(),keys=['id','name','email','role','status','unit','creator','approval'];
  const filtered=accountData.filter(account=>!query||keys.map(key=>String(accountValue(account,key))).join(' ').toLocaleLowerCase().includes(query));
  const sorted=[...filtered].sort((a,b)=>{const left=accountValue(a,accountSort.key),right=accountValue(b,accountSort.key),comparison=typeof left==='number'&&typeof right==='number'?left-right:String(left).localeCompare(String(right),undefined,{numeric:true,sensitivity:'base'});return accountSort.direction==='asc'?comparison:-comparison});
  const pageCount=Math.max(1,Math.ceil(sorted.length/accountPageSize));accountPage=Math.min(accountPage,pageCount);
  const first=(accountPage-1)*accountPageSize,visible=sorted.slice(first,first+accountPageSize),tableWrap=element('div',undefined,'table-wrap'),grid=document.createElement('table');grid.className='account-table';
  const headers=[['#',null],['Account ID','id'],['Account name','name'],['Email','email'],['Role','role'],['Status','status'],['Organizational unit','unit'],['Created by','creator'],['Approval context','approval'],['Password',null],['Actions',null]];
  const head=document.createElement('thead'),headRow=document.createElement('tr');
  headers.forEach(([label,key])=>{const th=document.createElement('th');if(key){const button=element('button',`${label}${accountSort.key===key?(accountSort.direction==='asc'?' ▲':' ▼'):''}`,'account-sort');button.type='button';button.setAttribute('aria-label',`Sort by ${label}`);th.setAttribute('aria-sort',accountSort.key===key?(accountSort.direction==='asc'?'ascending':'descending'):'none');button.addEventListener('click',()=>{accountSort=accountSort.key===key?{key,direction:accountSort.direction==='asc'?'desc':'asc'}:{key,direction:'asc'};refreshAccountGrid()});th.append(button)}else th.textContent=label;headRow.append(th)});head.append(headRow);
  const body=document.createElement('tbody');
  if(!visible.length){const row=document.createElement('tr'),cell=element('td',query?'No accounts match your search.':'No accounts found.');cell.colSpan=headers.length;row.append(cell);body.append(row)}
  visible.forEach((account,index)=>{
   const row=document.createElement('tr'),creator=account.creator?`${account.creator.first_name} ${account.creator.last_name} (${account.creator.role})`:'—',approval=account.approver?`Approved by ${account.approver.first_name} ${account.approver.last_name}`:(account.approved?'Approved':'Pending');
   const actions=element('div',undefined,'row-actions');
   if(account.status==='Pending'||(account.role==='CLP'&&account.status==='Active'&&!account.rider_approved))actions.append(actionButton('Approve',async()=>{await request('admin/accounts/approve.php',{method:'POST',body:{user_id:Number(account.id)}});showMessage('Account approved.');await load()},'button button-primary'));
   if(account.status==='Active'||['Suspended','Disabled'].includes(account.status)){const statusForm=document.createElement('form'),select=document.createElement('select'),save=element('button','Update','button button-quiet');select.setAttribute('aria-label',`New status for ${account.email}`);(account.status==='Active'?['Suspended','Disabled']:['Active']).forEach(status=>select.append(element('option',status)));save.type='submit';statusForm.className='ceo-status-form';statusForm.append(select,save);statusForm.addEventListener('submit',async event=>{event.preventDefault();try{await request('admin/accounts/status.php',{method:'POST',body:{user_id:Number(account.id),status:select.value}});showMessage('Account status updated.');await load()}catch(error){showMessage(error.message,true)}});actions.append(statusForm)}
    if(account.role!=='CEO')actions.append(actionButton('Reset password',()=>{passwordForm.reset();document.getElementById('ceo-password-target').textContent=`Reset credentials for ${account.first_name} ${account.last_name} (${account.email})`;passwordForm.dataset.userId=String(account.id);passwordDialog.showModal();passwordForm.elements.password.focus()},'button button-quiet'));
    if(['CLP','CLB'].includes(account.role))actions.append(actionButton('Issue / reset PINs',async()=>{if(!window.confirm(`Generate new Login and Debit PINs for ${account.first_name} ${account.last_name}? Existing PINs will stop working.`))return;const issued=await request('admin/accounts/pins/reset.php',{method:'POST',body:{user_id:Number(account.id)}});window.alert(`Account ID: ${issued.account_id}\nLogin PIN: ${issued.credentials.login_pin}\nDebit PIN: ${issued.credentials.debit_pin}\n\nSave these credentials now. They will not be shown again.`);await load()},'button button-quiet'));
    const values=[first+index+1,String(account.id).padStart(4,'0'),`${account.first_name||''} ${account.last_name||''}`.trim(),account.email,account.role,account.status,account.organizational_unit_id?`Unit ${account.organizational_unit_id}`:'—',creator,approval,'Protected · not viewable',actions];
   values.forEach((value,column)=>{const cell=document.createElement('td');if(column===9){cell.append(element('span',value,'account-password-state'))}else if(value instanceof Node)cell.append(value);else cell.textContent=value===null||value===undefined||value===''?'—':String(value);row.append(cell)});body.append(row)
  });
  grid.append(head,body);tableWrap.append(grid);
  const footer=element('div',undefined,'account-grid-footer'),start=sorted.length?first+1:0,end=Math.min(first+accountPageSize,sorted.length),count=element('p',`${start}–${end} of ${filtered.length} accounts${filtered.length!==accountData.length?` (filtered from ${accountData.length})`:''}`,'account-grid-count'),pagination=element('div',undefined,'account-pagination');
  const previous=element('button','Previous','button button-quiet account-page-button'),next=element('button','Next','button button-quiet account-page-button');previous.type=next.type='button';previous.disabled=accountPage<=1;next.disabled=accountPage>=pageCount;previous.addEventListener('click',()=>{accountPage--;refreshAccountGrid()});next.addEventListener('click',()=>{accountPage++;refreshAccountGrid()});pagination.append(previous,element('span',`Page ${accountPage} of ${pageCount}`,'account-grid-count'),next);footer.append(count,pagination);root.append(toolbar,tableWrap,footer);return root
 }
 function refreshAccountGrid(focusSearch=false,cursor=null){const current=content.querySelector('.account-grid');if(!current)return;current.replaceWith(renderAccountGrid(accountData));if(focusSearch){const search=content.querySelector('[aria-label="Search accounts"]');if(search){search.focus();if(cursor!==null)search.setSelectionRange(cursor,cursor)}}}
 function updateRiderFields(){const role=form.elements.role.value,isRider=role==='CLP',needsUnit=['AEX','CLP','CLB'].includes(role),unitField=document.getElementById('ceo-unit-field'),unit=form.elements.organizational_unit_id;unitField.hidden=!needsUnit;unit.disabled=!needsUnit;unit.required=needsUnit;riderFields.hidden=!isRider;riderFields.querySelectorAll('input,select').forEach(i=>{i.disabled=!isRider;i.required=isRider&&i.name!=='service_area_id'})}
 function readPhoto(file){return new Promise((resolve,reject)=>{const r=new FileReader;r.onload=()=>resolve(String(r.result).replace(/^data:[^;]+;base64,/,''));r.onerror=()=>reject(new Error('Could not read the selected profile photo.'));r.readAsDataURL(file)})}
 async function load(){
  const accountsResult=await request('admin/accounts/list.php');
  content.replaceChildren(
   actionButton('Create account',()=>dialog.showModal(),'button button-primary ceo-create-account-button'),
   card('Assigned accounts',renderAccountGrid(accountsResult.accounts)));
 }
 form.elements.role.addEventListener('change',updateRiderFields);
 document.getElementById('ceo-close-account').addEventListener('click',()=>dialog.close());
 document.getElementById('ceo-close-password').addEventListener('click',()=>passwordDialog.close());
 passwordDialog.addEventListener('close',()=>passwordForm.reset());
 passwordForm.addEventListener('submit',async event=>{
  event.preventDefault();const submit=passwordForm.querySelector('button[type="submit"]'),data=new FormData(passwordForm),password=String(data.get('password')||'');
  if(password.length<12||password.length>200){showMessage('Password must contain between 12 and 200 characters.',true);return}
  if(password!==String(data.get('password_confirm')||'')){showMessage('Passwords do not match.',true);return}
  submit.disabled=true;
  try{await request('admin/accounts/password-reset.php',{method:'POST',body:{user_id:Number(passwordForm.dataset.userId),password}});passwordDialog.close();passwordForm.reset();showMessage('Password updated. All active sessions for this account were revoked.');await load()}
  catch(error){showMessage(error.message,true)}
  finally{submit.disabled=false;passwordForm.reset()}
 });
 form.addEventListener('submit',async e=>{
  e.preventDefault();const submit=form.querySelector('button[type="submit"]');submit.disabled=true;
  try{const d=new FormData(form),role=String(d.get('role')),password=String(d.get('password')||'');if(password.length<12||password.length>200)throw new Error('Password must contain between 12 and 200 characters.');if(password!==String(d.get('password_confirm')||''))throw new Error('Passwords do not match.');
   const payload={role,email:String(d.get('email')||'').trim(),first_name:String(d.get('first_name')||'').trim(),last_name:String(d.get('last_name')||'').trim(),password};if(['AEX','CLP','CLB'].includes(role))payload.organizational_unit_id=Number(d.get('organizational_unit_id'));if(String(d.get('phone')||'').trim())payload.phone=String(d.get('phone')).trim();
   if(role==='CLP'){Object.assign(payload,{middle_name:String(d.get('middle_name')||'').trim(),birthdate:String(d.get('birthdate')||''),address:String(d.get('address')||'').trim(),phone:String(d.get('rider_phone')||'').trim(),vehicle_type:String(d.get('vehicle_type')||''),vehicle_make:String(d.get('vehicle_make')||'').trim(),vehicle_model:String(d.get('vehicle_model')||'').trim(),year_model:String(d.get('year_model')||''),plate_number:String(d.get('plate_number')||'').trim(),registration_valid_until:String(d.get('registration_valid_until')||''),drivers_license_number:String(d.get('drivers_license_number')||'').trim(),serial_number:String(d.get('serial_number')||'').trim()});if(!/^\d{11}$/.test(payload.phone))throw new Error('Mobile number must contain exactly 11 digits.');
    const photo=d.get('photo');if(!(photo instanceof File)||!photo.size)throw new Error('A Rider profile photo is required.');if(!['image/jpeg','image/png','image/webp'].includes(photo.type)||photo.size>2097152)throw new Error('Choose a JPEG, PNG, or WebP profile photo no larger than 2 MB.');payload.photo_base64=await readPhoto(photo);if(String(d.get('service_area_id')||''))payload.service_area_id=Number(d.get('service_area_id'))}
    const result=await request('admin/accounts/create.php',{method:'POST',body:payload});if(result.credentials)window.alert(`Account ID: ${result.account.account_id}\nLogin PIN: ${result.credentials.login_pin}\nDebit PIN: ${result.credentials.debit_pin}\n\nSave these credentials now. They will not be shown again.`);dialog.close();form.reset();updateRiderFields();showMessage(`${role==='CLP'?'Rider':role==='CLB'?'Commuter':role} account created.${result.account.status==='Pending'?' It is pending NAV approval.':''}`);await load()
  }catch(error){showMessage(error.message,true)}finally{submit.disabled=false}
 });
 document.getElementById('ceo-sign-out').addEventListener('click',async()=>{try{if(token)await request('auth/logout.php',{method:'POST'})}catch(error){showMessage(`Session revoke failed. ${error.message}`,true)}finally{sessionStorage.removeItem(tokenKey);window.location.assign(adminRoot)}});
 if(!token){window.location.replace(adminRoot);return}
 request('auth/me.php').then(async result=>{if(result.user.role!== 'CEO'){const dirs={AXMA:'AXMA',AEX:'EXA',NAV:'NAV',BCS:'BCS',BNK:'BNK'},target=dirs[result.user.role]?new URL(`${dirs[result.user.role]}/dashboard`,adminRoot):adminRoot;sessionStorage.removeItem(tokenKey);window.location.replace(target);return}document.getElementById('ceo-user').textContent=`${result.user.first_name} ${result.user.last_name}`;const options=await request('admin/account-creation-options.php');options.units.forEach(u=>{const o=element('option',`${u.organization_name} · ${u.name}`);o.value=u.id;form.elements.organizational_unit_id.append(o)});options.service_areas.forEach(a=>{const o=element('option',a.name);o.value=a.id;form.elements.service_area_id.append(o)});options.vehicle_types.forEach(type=>{const o=element('option',type);o.value=type;form.elements.vehicle_type.append(o)});await load()}).catch(error=>{sessionStorage.removeItem(tokenKey);showMessage(error.message,true);window.location.replace(adminRoot)});
})();
</script>
</body>
</html>
