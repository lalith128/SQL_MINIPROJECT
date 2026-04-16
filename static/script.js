var $=jQuery;

function showsec(nm){
$('.section').removeClass('active');
$('#sec-'+nm).addClass('active');
$('.navbar button').removeClass('active');
$(event.target).addClass('active');
if(nm=='patients')loadpat();
if(nm=='doctors')loaddoc();
if(nm=='appointments'){loadappt();loaddrop();}
if(nm=='treatments'){loadtreat();loaddrop();}
if(nm=='analytics')loadanalytics();
if(nm=='dashboard')loaddash();
}

function mktbl(rows,cols){
if(!rows.length)return '<i>No records.</i>';
var h='<table><tr>'+cols.map(c=>'<th>'+c[1]+'</th>').join('')+'</tr>';
rows.forEach(r=>{h+='<tr>'+cols.map(c=>'<td>'+(r[c[0]]??'')+'</td>').join('')+'</tr>';});
return h+'</table>';
}

function mkbar(rows,lk,vk){
if(!rows.length)return '<i>No data.</i>';
var mx=Math.max(...rows.map(r=>r[vk]));
var h='<div class="barchart">';
rows.forEach(r=>{
var p=(r[vk]/mx*100).toFixed(0);
h+='<div class="barrow"><div class="barlbl">'+r[lk]+'</div><div class="barfill" style="width:'+Math.max(p,1)+'%"></div><div class="barval">'+r[vk]+'</div></div>';
});
return h+'</div>';
}

function card(t,v,c){return '<div class="card"><div style="font-size:12px;color:'+c+';font-weight:bold">'+t+'</div><div style="font-size:22px;font-weight:bold;color:'+c+'">'+v+'</div></div>';}

async function loaddash(){
var[p,d,a,t]=await Promise.all([$.getJSON('/api/patients'),$.getJSON('/api/doctors'),$.getJSON('/api/appointments'),$.getJSON('/api/treatments')]);
var rv=t.reduce((s,x)=>s+x.cost,0);
$('#dashcards').html(card('Patients',p.length,'#000080')+card('Doctors',d.length,'#008000')+card('Appointments',a.length,'#800080')+card('Treatments',t.length,'#800000')+card('Revenue','₹'+rv.toLocaleString(),'#006060'));
var td=await $.getJSON('/api/analytics/topdoctors');
$('#dashtop').html(mkbar(td.slice(0,5),'name','total_consultations'));
var ds=await $.getJSON('/api/analytics/diseases');
$('#dashdis').html(mkbar(ds.slice(0,5),'diagnosis','cases'));
var r=await $.getJSON('/api/analytics/revenue');
$('#dashrev').html(mkbar(r,'month','total_revenue'));
}

async function loadpat(){var d=await $.getJSON('/api/patients');$('#tblpat').html(mktbl(d,[['patient_id','ID'],['name','Name'],['age','Age'],['gender','Gender']]));}
async function addpat(){await $.post('/api/patients',JSON.stringify({name:$('#pname').val(),age:+$('#page').val(),gender:$('#pgender').val()}),null,'json').fail(()=>{});loadpat();}

async function loaddoc(){var d=await $.getJSON('/api/doctors');$('#tbldoc').html(mktbl(d,[['doctor_id','ID'],['name','Name'],['specialization','Specialization']]));}
async function adddoc(){await $.post('/api/doctors',JSON.stringify({name:$('#dname').val(),specialization:$('#dspec').val()}),null,'json').fail(()=>{});loaddoc();}

async function loadappt(){var d=await $.getJSON('/api/appointments');$('#tblappt').html(mktbl(d,[['appointment_id','ID'],['patient_name','Patient'],['doctor_name','Doctor'],['specialization','Specialization'],['appointment_date','Date']]));}
async function addappt(){await $.post('/api/appointments',JSON.stringify({patient_id:+$('#apat').val(),doctor_id:+$('#adoc').val(),date:$('#adate').val()}),null,'json').fail(()=>{});loadappt();}

async function loadtreat(){var d=await $.getJSON('/api/treatments');$('#tbltreat').html(mktbl(d,[['treatment_id','ID'],['patient_name','Patient'],['diagnosis','Diagnosis'],['cost','Cost'],['treatment_date','Date']]));}
async function addtreat(){await $.post('/api/treatments',JSON.stringify({patient_id:+$('#tpat').val(),diagnosis:$('#tdiag').val(),cost:+$('#tcost').val(),date:$('#tdate').val()}),null,'json').fail(()=>{});loadtreat();}

async function loaddrop(){
var[p,d]=await Promise.all([$.getJSON('/api/patients'),$.getJSON('/api/doctors')]);
var ph=p.map(x=>'<option value="'+x.patient_id+'">'+x.name+'</option>').join('');
$('#apat,#tpat').html(ph);
$('#adoc').html(d.map(x=>'<option value="'+x.doctor_id+'">'+x.name+'</option>').join(''));
}

async function loadanalytics(){
var[td,rv,ds,vs,pf]=await Promise.all([$.getJSON('/api/analytics/topdoctors'),$.getJSON('/api/analytics/revenue'),$.getJSON('/api/analytics/diseases'),$.getJSON('/api/analytics/visitfreq'),$.getJSON('/api/analytics/docperf')]);
$('#antopdocs').html(mktbl(td,[['doctor_id','ID'],['name','Doctor'],['specialization','Specialization'],['total_consultations','Consultations']]));
$('#anrev').html(mktbl(rv,[['month','Month'],['total_revenue','Revenue'],['total_treatments','Treatments']]));
$('#andis').html(mktbl(ds,[['diagnosis','Disease'],['cases','Cases']]));
$('#anvis').html(mktbl(vs,[['patient_id','ID'],['name','Patient'],['age','Age'],['gender','Gender'],['total_visits','Visits'],['last_visit','Last Visit']]));
$('#anperf').html(mktbl(pf,[['doctor_id','ID'],['name','Doctor'],['specialization','Specialization'],['unique_patients','Unique Patients'],['total_appointments','Appointments'],['revenue_generated','Revenue']]));
}

$.ajaxSetup({contentType:'application/json'});
loaddash();
