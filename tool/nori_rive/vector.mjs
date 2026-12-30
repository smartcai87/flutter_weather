// Small Rive 7 encoder for this character. Field and object IDs follow
// https://github.com/rive-app/rive-runtime/tree/main/dev/defs
import { writeFileSync } from 'node:fs';

const bytes = [...Buffer.from('RIVE'), 7, 0, 0, 0];
const floats = new Set([7,8,11,12,13,14,15,16,17,18,20,21,24,25,33,34,35,39,42,46,47,58,70,84,85,86,87]);
const scratch = Buffer.alloc(4);
function uint(n) {
  if (!Number.isSafeInteger(n) || n < 0) throw Error('Invalid uint ' + n);
  while(n>127) {bytes.push((n & 127) | 128); n >>>= 7;}
  bytes.push(n);
}
let id = -2; // The backboard precedes artboard object 0.
function object(type,fields = {}) {
  uint(type);
  for(const [key, value] of Object.entries(fields)){
    if(value == null) continue;
    const k = +key;
    uint(k);
    if(k===4 || k===55 || k===138) {
      const s = Buffer.from(value);
      uint(s.length);
      bytes.push(...s);
    } else if (k===37 || k===38) {
      if(!/^[a-f\d]{6}([a-f\d]{2})?$/i.test(value)) throw Error('Bad paint ' + value);
      const c = Buffer.from(value,'hex');
      bytes.push(c[2],c[1],c[0],c[3] ?? 255);
    } else if (floats.has(k)){
      if(!Number.isFinite(value)) throw Error('Bad number for field ' + k);
      scratch.writeFloatLE(value); bytes.push(...scratch);
    } else uint(value);
  }
  uint(0);
  return ++id;
}
export function board(name,width,height){
  object(23);
  return object(1,{4:name,7:width,8:height,236:0});
}

export function node(p,name,x=0,y=0,{r=0,sx=1,sy=1,a=1}={}){
  return object(2,{4:name,5:p,13:x,14:y,15:r,16:sx,17:sy,18:a});
}
// The paths under source mask this group's children in artboard coordinates.
export function clip(group,source){
  object(42,{5:group,92:source});
}
// Draw in artboard coordinates while giving each group its own moving origin.
export function pivot(p,name,x,y,draw,opts){
  const handle = node(p,name,x,y,opts);
  draw(node(handle,null,-x,-y));
  return handle;
}

export const grad = (x,y,u,v,...colors)=>({x,y,u,v,colors});
export const radial = (x,y,r,...colors)=>({x,y,u:x+r,v:y,colors,radial:true});
function paint(parent,style,width){
  if(!style) return;
  const p = width ? object(24,{5:parent,47:width,48:1,49:1,50:1}) : object(20,{5:parent});
  if(typeof style==='string') object(18,{5:p,37:style});
  else {
    const g = object(style.radial?17:22,{5:p,42:style.x,33:style.y,34:style.u,35:style.v,46:1});
    style.colors.forEach((c,i)=>{
      const [stop,color] = Array.isArray(c)?c:[i/(style.colors.length-1),c];
      object(19,{5:g,38:color,39:stop});
    });
  }
}

// Convert absolute M, L, Q, C and Z segments to Rive polar handles.
function curves(parent,data,targets){
  const tokens = data.match(/[MLCQZ]|-?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?/gi);
  let i=0, command, vertices=[];
  const read = ()=>+tokens[i++];
  function finish(closed) {
    if(!vertices.length)return;
    const start=vertices[0], last=vertices.at(-1);
    if(closed && start.x===last.x && start.y===last.y) {
      start.in=last.in;
      vertices.pop();
    }
    const path = object(16,{5:parent,32:+closed});
    for(const v of vertices) {
      const props={5:path,24:v.x,25:v.y};
      if(!v.in && !v.out){
        const index=object(5,props);
        targets?.push({id:index,...v});
        continue;
      }
      for(const [point,base] of [[v.in,84],[v.out,86]]) {
        const [x,y]=point??[v.x,v.y];
        props[base]=Math.atan2(y-v.y,x-v.x);
        props[base+1]=Math.hypot(y-v.y,x-v.x);
      }
      const index=object(6,props);
      targets?.push({id:index,...v,inAngle:props[84],outAngle:props[86]});
    }
    vertices=[];
  }
  while(i<tokens.length){
    if(/^[A-Z]$/.test(tokens[i])) command=tokens[i++];
    const prev=vertices.at(-1);
    if(command==='M'){finish(false); vertices.push({x:read(),y:read()}); command='L';}
    else if(command==='L') vertices.push({x:read(),y:read()});
    else if(command==='C'){
      prev.out=[read(),read()];
      vertices.push({in:[read(),read()],x:read(),y:read()});
    } else if(command==='Q'){
      const a=read()*2,b=read()*2,x=read(),y=read();
      prev.out=[(prev.x+a)/3,(prev.y+b)/3];
      vertices.push({in:[(x+a)/3,(y+b)/3],x,y});
    } else if(command==='Z'){finish(true);command=null;}
    else throw Error('Unexpected path command in ' + data);
  }
  finish(false);
}

// Rive stacks shapes front to back. Author the scene in painter's order.
const shapes = [];
function draw(...shape) { shapes.push(shape); }
function writeShape(parent,geometry,fill,stroke,width,targets) {
  const shape=object(3,{5:parent});
  if(typeof geometry==='string')curves(shape,geometry,targets);
  else {
    const [x,y,rx,ry]=geometry;
    object(4,{5:shape,13:x,14:y,20:rx*2,21:ry*2});
  }
  paint(shape,fill);
  paint(shape,stroke,width);
  return shape;
}
// Optional per-path array receives references for vertex animation on timeline creation.
export const path=(p,d,fill,stroke=null,w=2.5,targets)=>draw(p,d,fill,stroke,w,targets);
export const ellipse=(p,x,y,rx,ry,color,stroke,w=2.5)=>draw(p,[x,y,rx,ry],color,stroke,w);
export const dot=(p,x,y,r,c,s,w)=>ellipse(p,x,y,r,r,c,s,w);
export const line=(p,d,c,w=2.5)=>path(p,d,null,c,w);

const props={x:13,y:14,r:15,sx:16,sy:17,a:18,vx:24,vy:25,inAngle:84,outAngle:86};
let count=0;
export function timeline(name,frames,loop=true) {
  while(shapes.length) writeShape(...shapes.pop());
  object(31,{55:name,56:60,57:frames,59:+loop});
  const index=count++;
  function add(target,tracks){
    if(target==null)throw Error('Missing target on '+name);
    object(25,{51:target});
    for(const [prop,keys] of Object.entries(tracks)){
      if(!(prop in props))throw Error(prop);
      object(26,{53:props[prop]});
      let last=-1;
      for(const [frame,value] of keys){
        if(frame<=last||frame>frames)throw Error('Invalid times on '+name);
        object(30,{67:frame,68:1,70:value});
        last=frame;
      }
    }
    return add;
  }
  return {index,add};
}

// Each track has an entry, exit, any state and one or two animation states.
// A trigger returns at the end of its one-shot. A bool holds the second state.
export function machine(name,inputs,layers) {
  object(53,{55:name});
  const keys=Object.keys(inputs);
  for(const k of keys) object(inputs[k]==='trigger'?58:59,{138:k});
  for(const [label,from,to,key,blend=0,reverseBlend=blend] of layers) {
    object(57,{138:label});
    object(62); object(63); object(65,{151:3}); object(64);
    object(61,{149:from.index});
    if(!to)continue;
    const input=keys.indexOf(key);
    const trigger=inputs[key]==='trigger';
    object(65,{151:4,158:blend});
    object(trigger?68:71,{155:input});
    object(61,{149:to.index});
    if(trigger) object(65,{151:3,152:12,160:100});
    else {object(65,{151:3,158:reverseBlend});object(71,{155:input,156:1});}
  }
}
export function save(file){writeFileSync(file,Buffer.from(bytes));}
