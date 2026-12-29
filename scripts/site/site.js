"use strict";
const $ = id => document.getElementById(id);
const base = new URL(".", document.currentScript.src).href;
const {palettes,photos} = catalog;
const types = {categorical:"Categórica",binary:"Binaria",sequential:"Secuencial",diverging:"Divergente"};
const find = id => palettes.find(p=>p.id===id);
const featured = ["collpa-de-tambopata","andenes-de-moray","gallito-de-las-rocas","mantos-paracas",
  ...Object.keys(photos).filter(id=>!["collpa-de-tambopata","andenes-de-moray","gallito-de-las-rocas","mantos-paracas"].includes(id))];
const bar = (p,style="bar") => '<div class="'+style+'">'+p.colours.map(c=>
  '<span style="background:'+c+'" title="'+c+'"></span>').join("")+'</div>';
function credit(p){
  const a=photos[p.id];
  if(!a)return "";
  const l=a.license;
  const license=l==="PD"?"Dominio público":l==="CC0"?"CC0":
    '<a href="https://creativecommons.org/licenses/'+l+'/">CC '+l.toUpperCase().replace("/"," ")+'</a>';
  return '<a href="'+a.source+'">'+a.author+'</a> · '+license+' · Recorte';
}
let slide=0;
function discover(){
  const p=find(featured[slide]);
  $("cover").src=base+p.id+".webp";
  $("cover").alt=p.name;
  $("title").textContent=p.name;
  $("open").href="#estudio/"+p.id;
  $("strip").innerHTML=bar(p);
  $("credit").innerHTML=credit(p);
}
discover();
setInterval(()=>{
  if(document.hidden || $("inicio").hidden || matchMedia("(prefers-reduced-motion: reduce)").matches ||
     $("hero").contains(document.activeElement))return;
  slide=(slide+1)%featured.length;
  discover();
},5000);
function options(id,list,value){
  $(id).replaceChildren(...list.map(([key,label])=>new Option(label,key)));
  if(list.some(([key])=>String(key)===String(value)))$(id).value=value;
}
const normalize=s=>s.normalize("NFD").replace(/\p{M}/gu,"").toLowerCase();
let studio=false;
function filters(p){
  const t=p?.type ?? $("type").value;
  const categorical=t==="categorical";
  $("sizes").hidden=!categorical;
  const sizes=[...new Set(palettes.filter(q=>q.type===t).map(q=>q.colours.length))].sort((a,b)=>a-b);
  options("size",[...(studio?[]:[["","Todos"]]),...sizes.map(n=>[n,n])],p?.colours.length??$("size").value);
  const matches=palettes.filter(q=>(!t||q.type===t)&&(!categorical||!$("size").value||q.colours.length===+$("size").value));
  if(studio){
    options("choice",matches.map(q=>[q.id,q.name]),p?.id);
    renderFigure();
    return;
  }
  $("cards").innerHTML=matches.filter(q=>normalize(q.name+" "+q.id).includes(normalize($("search").value))).map(q=>{
    const art=photos[q.id]?'<img loading="lazy" alt="" src="'+base+q.id+'.webp">'+bar(q):bar(q,"poster");
    return '<article><button class="card" data-id="'+q.id+'">'+art+'<h3>'+q.name+'</h3>'+
      types[q.type]+' · '+q.colours.length+'</button><div class="source">'+credit(q)+'</div></article>';
  }).join("")||"No se encontraron paletas.";
}
// Row heights and panel widths follow make_gallery in app/lib/plots.R.
const layouts={
 categorical:[[39,38,61,31],[[1,1,1],[1,1,1],[1,1,1],[1.1,1]]],
 binary:[[1.25,.72,.85],[[1,1,1],[1],[1]]],
 sequential:[[1,1],[[.85,1.15],[1.08,.92]]],
 diverging:[[1,1.15,.85],[[1,1],[1.08,.92],[1]]]
};
const sum=a=>a.reduce((x,y)=>x+y,0);
function bounds(type){
  const [rows,widths]=layouts[type];
  return widths.flatMap((row,i)=>row.map((w,j)=>[
    sum(row.slice(0,j))/sum(row),sum(rows.slice(0,i))/sum(rows),w/sum(row),rows[i]/sum(rows)
  ]));
}
function renderFigure(){
  const p=find($("choice").value);
  history.replaceState(null,"","#estudio/"+p.id);
  $("colors").innerHTML=bar(p);
  $("download").href=$("figure").src=base+p.figure_path;
  $("copy").textContent="Copiar código R";
  options("panel",[["","Figura completa"],...bounds(p.type).map((_,i)=>[i,"Panel "+String.fromCharCode(97+i)])]);
  options("other",palettes.filter(q=>q.type===p.type&&q!==p).map(q=>[q.id,q.name]));
  compare();
}
function compare(){
  const panel=$("panel").value;
  $("figure").hidden=panel!=="";
  $("other").hidden=panel==="";
  $("pair").replaceChildren();
  if(panel==="")return;
  for(const id of ["choice","other"]){
    const p=find($(id).value);
    const [x,y,w,h]=bounds(p.type)[panel];
    const section=document.createElement("section"),frame=document.createElement("div"),img=new Image();
    section.textContent=p.name;
    img.onload=()=>frame.style.aspectRatio=img.naturalWidth*w/(img.naturalHeight*h);
    img.alt=p.name+" · "+$("panel").selectedOptions[0].text;
    img.style.cssText="width:"+100/w+"%;left:"+(-100*x/w)+"%;top:"+(-100*y/h)+"%";
    img.src=base+p.figure_path;
    frame.append(img);section.append(frame);$("pair").append(section);
  }
}
function route(){
  const [view,id]=location.hash.split("/");
  studio=view==="#estudio";
  const p=studio?(find(id)||palettes[0]):null;
  for(const key of ["inicio","collection","cards"])$(key).hidden=studio;
  for(const key of ["studio","workspace","choices"])$(key).hidden=!studio;
  options("type",[...(studio?[]:[["","Todas"]]),...Object.entries(types)],p?.type);
  filters(p);
  if(view==="#coleccion")$("collection").scrollIntoView();
  else if(view==="#instalar")$("instalar").scrollIntoView();
  else scrollTo(0,0);
}
$("cards").onclick=e=>{
  const card=e.target.closest("button");
  if(card)location.hash="estudio/"+card.dataset.id;
};
$("type").onchange=()=>{
  $("size").replaceChildren();
  filters();
};
$("size").onchange=$("search").oninput=()=>filters();
$("choice").onchange=renderFigure;
$("panel").onchange=$("other").onchange=compare;
$("copy").onclick=async()=>{
  const code=find($("choice").value).r_code;
  try{await navigator.clipboard.writeText(code);$("copy").textContent="Copiado";}
  catch{prompt("Código R",code);}
};
window.onhashchange=route;
route();
