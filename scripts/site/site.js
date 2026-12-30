"use strict";
const $ = id => document.getElementById(id);
const base = new URL(".", document.currentScript.src).href;
const {palettes,photos} = catalog;
const types = {categorical:"Categorical",binary:"Binary",sequential:"Sequential",diverging:"Diverging"};
const find = id => palettes.find(p=>p.id===id);
const featured = ["collpa-de-tambopata","andenes-de-moray","gallito-de-las-rocas","mantos-paracas",
  ...Object.keys(photos).filter(id=>!["collpa-de-tambopata","andenes-de-moray","gallito-de-las-rocas","mantos-paracas"].includes(id))];
const bar = (p,style="bar") => '<div class="'+style+'">'+p.colours.map(c=>
  '<span style="background:'+c+'" title="'+c+'"></span>').join("")+'</div>';
function credit(p){
  const a=photos[p.id];
  if(!a)return "";
  const l=a.license;
  if(l==="preview")return '<a href="'+a.source+'">Preview only · Photo source ↗</a>';
  if(l.startsWith("cc-"))return '<a href="'+a.source+'">'+a.author+' · '+l.toUpperCase().replace("CC-","CC ")+' ↗</a> · Cropped';
  const license=l==="Pexels"?'<a href="https://www.pexels.com/license/">Pexels License</a>':l==="PD"?"Public domain":l==="CC0"?"CC0":
    '<a href="https://creativecommons.org/licenses/'+l+'/">CC '+l.toUpperCase().replace("/"," ")+'</a>';
  return '<a href="'+a.source+'">'+a.author+'</a> · '+license+' · Cropped';
}
let slide=0;
const motion=matchMedia("(prefers-reduced-motion: reduce)");
let generation=0;
async function discover(){
  const ticket=++generation;
  const p=find(featured[slide]);
  const incoming=new Image();
  incoming.src=base+p.id+".webp";
  try{await incoming.decode();}catch{return;}
  if(ticket!==generation)return;
  if($("cover").src && !motion.matches){
    $("back").src=$("cover").src;
    $("cover").animate([{opacity:0},{opacity:1}],{duration:750,easing:"ease-in-out"});
    $("title").animate([{opacity:0,transform:"translateY(8px)"},{opacity:1,transform:"none"}],{duration:550});
  }
  $("cover").src=incoming.src;
  $("meta").textContent=types[p.type]+"  /  "+p.colours.length+" colors";
  $("cover").alt=p.name;
  $("title").textContent=p.name;
  $("open").href="#studio/"+p.id;
  $("strip").innerHTML=bar(p);
  $("credit").innerHTML=credit(p);
}
motion.addEventListener("change",()=>{
  if(motion.matches)for(const id of ["cover","title"])$(id).getAnimations().forEach(a=>a.finish());
});
discover();
setInterval(()=>{
  if(document.hidden || $("home").hidden || motion.matches ||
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
  options("size",[...(studio?[]:[["","All"]]),...sizes.map(n=>[n,n])],p?.colours.length??$("size").value);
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
  }).join("")||"No palettes found.";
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
  history.replaceState(null,"","#studio/"+p.id);
  $("colors").replaceChildren(...p.colours.map(hex=>{
    const button=document.createElement("button");
    button.style.setProperty("--color",hex);
    button.textContent=hex;
    button.title="Copy "+hex;
    button.onclick=async()=>{
      try{
        await navigator.clipboard.writeText(hex);
        button.textContent="Copied";
        setTimeout(()=>button.textContent=hex,1200);
      }catch{prompt("Hex color",hex);}
    };
    return button;
  }));
  const discrete=["binary","categorical"].includes(p.type);
  const data=discrete
    ? 'data.frame(group = factor(seq_len('+p.colours.length+')), value = seq_len('+p.colours.length+'))'
    : 'expand.grid(x = 1:40, y = 1:40)';
  const mapping=discrete?'group, value, fill = group':
    'x, y, fill = '+(p.type==="diverging"?"x - y":"x + y");
  $("example").textContent=[
    "library(ggplot2)", "library(perucolors)", "",
    "df <- "+data, "ggplot(df, aes("+mapping+")) +",
    discrete?"  geom_col() +":"  geom_tile() +",
    '  scale_fill_peru("'+p.id+'") +', "  theme_nature()"
  ].join("\n");
  $("figure").src=base+p.figure_path;
  $("copy").textContent="Copy R code";
  // Categorical figures simulate data separately for each number of groups.
  const alternatives=palettes.filter(q=>q!==p&&q.type===p.type&&
    (p.type!=="categorical"||q.colours.length===p.colours.length));
  const hasAlternatives=alternatives.length>0;
  const panels=hasAlternatives?bounds(p.type).map((_,i)=>[i,"Panel "+String.fromCharCode(97+i)]):[];
  options("panel",[["","Full figure"],...panels]);
  options("other",alternatives.map(q=>[q.id,q.name]));
  $("panel").disabled=!hasAlternatives;
  const unavailableMessage=p.type==="categorical"
    ? `No other categorical palette has ${p.colours.length} colors.`
    : `No other ${types[p.type].toLowerCase()} palette is available.`;
  const status=$("comparison-status");
  status.hidden=hasAlternatives;
  status.textContent=hasAlternatives?"":unavailableMessage;
  compare();
}
function compare(){
  const panel=$("panel").value;
  const active=panel!==""&&$("other").value!=="";
  $("figure").hidden=active;
  $("other").hidden=!active;
  $("pair").replaceChildren();
  if(!active)return;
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
  studio=view==="#studio";
  document.body.classList.toggle("studio",studio);
  const p=studio?(find(id)||palettes[0]):null;
  for(const key of ["home","collection","cards"])$(key).hidden=studio;
  for(const key of ["studio","workspace","choices"])$(key).hidden=!studio;
  options("type",[...(studio?[]:[["","All"]]),...Object.entries(types)],p?.type);
  filters(p);
  if(view==="#collection")$("collection").scrollIntoView();
  else if(view==="#cite")$("cite").scrollIntoView();
  else if(view==="#install")$("install").scrollIntoView();
  else scrollTo(0,0);
}
$("cards").addEventListener("click",e=>{
  const card=e.target.closest("button");
  if(card)location.hash="studio/"+card.dataset.id;
});
$("type").onchange=()=>{
  $("size").replaceChildren();
  filters();
};
$("size").onchange=$("search").oninput=()=>filters();
$("choice").onchange=renderFigure;
$("panel").onchange=$("other").onchange=compare;
$("copy").onclick=async()=>{
  const code=$("example").textContent;
  try{await navigator.clipboard.writeText(code);$("copy").textContent="Copied";}
  catch{prompt("R code",code);}
};
window.onhashchange=route;
route();
