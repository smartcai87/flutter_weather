// Weather and action tracks shared by Paige and Puff. Create every shape
// before the first call to timeline(), which fixes the Rive draw order.
import {
  node, pivot, path as P, dot as D, line as L, grad as G, radial as R,
  timeline, machine,
} from './vector.mjs';

const V = (y,v,...stops) => G(0,y,0,v,...stops);
const glow=(q,x,y,r,c)=>D(q,x,y,r,R(x,y,r,c,c.slice(0,6)+'00'));

export function joints() {
  const j={};
  function group(parent,name,x=0,y=0,opts) {
    let local;
    j[name]=pivot(parent,name,x,y,q=>{local=q;},opts);
    return local;
  }
  return {j,group};
}

export function star(q,x,y,r,col){
  const s=node(q,null,x,y,{sx:r,sy:r});
  P(s,'M0 -1 Q.12 -.09 .78 0 Q.12 .09 0 1 Q-.12 .09 -.78 0 Q-.12 -.09 0 -1Z',col);
}

export function ease(...keys) {
  const out=[keys[0]];
  for (let i=1;i<keys.length;i++) {
    const [a,x]=keys[i-1], [b,y]=keys[i];
    if (x!==y) for(let f=a+2;f<b;f+=2){
      const t=(f-a)/(b-a);
      out.push([f,x+(y-x)*t*t*(3-2*t)]);
    }
    out.push([b,y]);
  }
  return out;
}

// Timelines use 60 Hz ticks. Sampled cubic easing is independent of the
// runtime's interpolation defaults.
export const K=v=>[[0,v]];
export const wave=(v,amplitude,period=180,lag=0)=>Array.from({length:61},(_,i)=>{
  const f=i*6;
  return [f,v+amplitude*Math.sin((f-lag)*Math.PI*2/period)];
});

export function weatherArt({art,head,group,gold,cheeks,places=[[80,58],[65,223],[119,14],[96,340],[445,55],[475,140],[461,273],[407,369]]}) {
  const weather={};
  for(const name of ['Rain','Snow','Hot','Clear','Storm']){
    weather[name]=group(art,name,0,0,{a:0});
  }
  for (const [i,[x,y]] of places.entries()){
    const q=group(weather.Rain,'Drop'+i,x,y);
    const d=node(q,null,x,y,{r:.23});
    P(d,'M0 -10 C0 -8 -6 -1 -6 2 C-6 11 6 11 6 2 Q6 -2 0 -10Z',
      V(-9,9,'e9fdff','58cefb','318ffe','b1fffe'),'f2fffe',1.25);
    D(d,-2,1,1.55,'ffffff');
    const flake=group(weather.Snow,'Flake'+i,x,y);
    D(flake,x,y,9.5,'70bcdb6a');
    for(let n=0;n<6;n++){
      L(node(flake,null,x,y,{r:n*Math.PI/3}),'M0 0 L0 -10 M-3 -8 L0 -5 L3 -8','fffefe',1.9);
    }
  }
  for(const side of [-1,1]){
    glow(group(head,'Blush'+side,0,0,{a:0}),...cheeks[side<0?0:1],'ff594a85');
    const steam=node(weather.Hot,null,270+side*176,175,{sx:side});
    L(steam,'M6 42 C-12 25 22 23 6 4 M19 31 Q31 22 21 14','df573f',4.1);
    const ray=node(weather.Clear,null,270+side*173,177);
    star(ray,0,0,14,'fffeaf');
    star(ray,side*24,-21,7,'ffffff');
    const bolt=node(weather.Storm,null,270+side*178,135,{sx:side});
    P(bolt,'M-5 -30 L18 -30 L2 -8 L15 -8 L-13 26 L-6 1 L-19 1Z',gold(-30,26),'fff5da',1.8);
  }
  return {weather,places};
}

export function speechTracks(j) {
  const hold=timeline('Quiet',60);
  hold.add(j.Speak,{a:K(0),sy:K(.1)})(j.Smile,{a:K(1)});
  const speech=timeline('Report',144,false);
  const beats=ease([0,0],[8,.85],[17,.1],[23,.7],[32,0],[38,.9],[46,.15],[52,.72],[63,0],[70,0],[78,.95],[86,.08],[93,.62],[107,0],[118,.88],[124,.1],[133,.73],[144,0]);
  const mouth=beats.map(([f,n])=>[f,Math.min(1,n*8)]);
  speech.add(j.Speak,{a:mouth,sy:beats})(j.Smile,{a:mouth.map(([f,n])=>[f,1-n])});
  return {hold,speech};
}

export function reaction(j,name,frames) {
  const rest=timeline('Collect',60);
  const poke=timeline(name,frames,false);
  function move(name,property,...keys){
    rest.add(j[name],{[property]:K(keys[0][1])});
    poke.add(j[name],{[property]:ease(...keys)});
  }
  return {rest,poke,move};
}

// Eyelids settle on the lash line. Idle breathing and natural blinks keep
// running beneath this layer. A tap can reverse even a half-finished nod.
export function nightLayers(j) {
  const awake=timeline('Alert',60);
  awake.add(j.Awake,{sy:K(1),a:K(1)})(j.Drowsy,{a:K(0)})(j.Nod,{y:K(0)});
  const sleep=timeline('Drift off',48,false);
  sleep.add(j.Awake,{
    sy:ease([0,1],[15,.72],[22,.83],[41,.05]),
    a:ease([0,1],[35,1],[41,0]),
  })(j.Drowsy,{a:ease([0,0],[35,0],[41,1])})
    (j.Nod,{y:ease([0,0],[16,2],[22,1],[44,5],[48,4.6])});
  const rest=timeline('At ease',60);
  rest.add(j.Startle,{sy:K(1),sx:K(1)})(j.Lift,{y:K(0)});
  const wake=timeline('Wake up',45,false);
  wake.add(j.Startle,{
    sy:ease([0,1],[10,1.2],[23,1.1],[36,.98],[45,1]),
    sx:ease([0,1],[11,1.045],[34,1]),
  })(j.Lift,{y:ease([0,0],[4,1],[13,-7],[25,1],[33,-1],[45,0])});
  return [['Rest',awake,sleep,'Sleepy',0,130],['Surprise',rest,wake,'Wake']];
}

export function weatherMachine({j,idle,hold,speech,rest,poke,weather,places}) {
  const inputs={Talk:'trigger',Poke:'trigger',Sleepy:'bool',Wake:'trigger'};
  const layers=[['Idle',idle],['Speech',hold,speech,'Talk'],['Reaction',rest,poke,'Poke']];
  for(const name of Object.keys(weather)){
    const off=timeline('No '+name,60);
    const on=timeline(name,120);
    if(name==='Hot') for(const s of [-1,1]){
      off.add(j['Blush'+s],{a:K(0)});
      on.add(j['Blush'+s],{a:K(1)});
    }
    const target=j[name];
    off.add(target,{a:K(0)});
    on.add(target,{a:K(1)});
    if(name==='Hot'||name==='Clear'||name==='Storm'){
      on.add(target,{y:ease([0,0],[60,-8],[120,0])});
    }
    if(name==='Rain'||name==='Snow'){
      for (const [i,[x,y]] of places.entries()){
        const rain=name==='Rain';
        const track=fn=>Array.from({length:61},(_,k)=>{
          const period=rain?40:120;
          return [2*k,fn(((2*k+i*14)%period)/period)];
        });
        on.add(j[(rain?'Drop':'Flake')+i],{
          x:track(t=>x+(rain?-20*t:11*Math.sin(6.28*t))),
          y:track(t=>y+108*t),
          a:track(t=>Math.max(0,Math.min(.99,t*8,(.94-t)*8))),
          r:track(t=>rain?0:t*1.8),
        });
      }
    }
    inputs[name]='bool';
    layers.push([name,off,on,name,150]);
  }
  machine('Weather',inputs,[...layers,...nightLayers(j)]);
}
