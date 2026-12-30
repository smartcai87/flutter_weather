// The scenery belongs to the demo. The character's Rive artboard is transparent.
const TAU = Math.PI * 2;
function mix(a,b,k){
  const rgb=[0,2,4].map(i=>[a,b].map(c=>parseInt(c.slice(i,i+2),16)));
  return 'rgb('+rgb.map(([x,y])=>Math.round(x*(1-k)+y*k)).join(',')+')';
}

function paintSea(c,w,h,movie,t,wet,actor,sideView){
  const color=(a,b)=>mix(a,b,wet);
  const size=Math.min(w,h);
  const span=Math.min(w*(movie?.875:.945),h*(movie?.865:.71));
  const middle=h*(movie?.498:.481);
  const floor=middle+span*.444;
  const horizon=floor-span*.247;
  const base=w/2;
  function gradient(y,end,...colors){
    const g=c.createLinearGradient(0,y,0,end);
    colors.forEach((col,i)=>g.addColorStop(i/(colors.length-1),col));
    return g;
  }
  function shape(d,fill,edge=null,weight=1){
    const p=new Path2D(d);
    if(fill){c.fillStyle=fill;c.fill(p);}
    if(edge){c.strokeStyle=edge;c.lineWidth=weight;c.stroke(p);}
  }
  function oval(x,y,rx,ry,fill){
    c.fillStyle=fill;c.beginPath();c.ellipse(x,y,rx,ry,0,0,TAU);c.fill();
  }
  function shine(x,y,s,fill){
    c.save();c.translate(x,y);c.scale(s,s);
    shape('M0 -1Q.06 -.12 .87 0Q.06 .12 0 1Q-.06 .12 -.87 0Q-.06 -.12 0 -1',fill);
    c.restore();
  }
  function cloud(x,y,scale,alpha){
    c.save();c.translate(x,y);c.scale(scale,scale);c.globalAlpha=alpha;
    shape('M-186 9Q-187 -19 -145 -32C-139 -67 -95 -90 -65 -66C-37 -155 89 -146 106 -52C145 -68 190 -36 195 10Z',
      gradient(-117,9,color('ffffff','d4e4f9'),color('f6ffff','c5daf3'),color('e0f9ff','b4d3ef')));
    shape('M-143 -33 Q-116 -93 -65 -66 C-24 -165 83 -128 102 -59 Q64 -123 -1 -99 Q-47 -82 -51 -39 Q-87 -74 -143 -33Z',color('ffffff','e6f2ff'));
    c.restore();
  }
  c.save();
  c.lineCap='round';c.lineJoin='round';
  c.fillStyle=gradient(0,horizon,color('83d7fd','779cc9'),color('bdeeff','aac9eb'),color('fffcd9','e1ecff'));
  c.fillRect(0,0,w,h);
  const sx=base-span*.438,sy=horizon-span*.456;
  const sunSize=span*.070;
  const sunY=sy+span*.06*wet;
  c.save();c.globalAlpha=1-wet;
  const halo=c.createRadialGradient(sx,sunY,sunSize*.8,sx,sunY,sunSize*3.5);
  halo.addColorStop(0,'#fff8c6aa');halo.addColorStop(1,'#fffbcd00');
  oval(sx,sunY,sunSize*3.6,sunSize*3.6,halo);
  c.translate(sx,sunY);
  oval(0,0,sunSize,sunSize,gradient(-sunSize,sunSize,'#fff098','#ffcc60'));
  c.rotate(TAU*t/(9*12));
  for(let i=0;i<9;i++){
    c.rotate(TAU/9);c.fillStyle='#ffed98';
    c.beginPath();c.roundRect(-sunSize*.066,sunSize*1.26,sunSize*.132,sunSize*.3,sunSize*.066);c.fill();
  }
  c.restore();
  const drift=Math.sin(t*TAU/12)*span*.02;
  const bank=span/640;
  cloud(sx-span*.115+drift,sunY+span*.082,.61*bank,.99);
  cloud(base+span*.54-drift,horizon-span*.428,.64*bank,.8);
  cloud(base+span*.31-drift,horizon-span*.49,.21*bank,.8);
  cloud(0+drift,horizon+1,1.18*bank,.75);
  cloud(w-drift,horizon+1,1.53*bank,.86);
  cloud(w*.27-drift,horizon+5,1.17*bank,.76);
  cloud(w*.77+drift,horizon+5,.95*bank,.76);
  cloud(base-span*.52,horizon+5,.72*bank,.92);
  cloud(base+span*.56,horizon+5,.83*bank,.97);
  for(const [x,y,s] of [[.357,.549,.64],[.415,.528,.37],[-.363,.28,.41]]) {
    c.save();c.translate(base+span*x+drift*1.25,horizon-span*y+Math.sin(t*TAU/6)*bank*4);
    c.scale(bank*s,bank*s);c.globalAlpha=.46-.26*wet;
    shape('M-23 -3 Q-9 -7 0 7 Q6 -6 24 -8',null,'#377ca9',4.2);
    c.restore();
  }
  // Distant islands and a tiny sail.
  c.save();c.translate(base,horizon+1);c.scale(bank,bank);
  for(const side of [-1,1]){
    c.save();c.scale(side,1);
    shape('M160 0C260 -5 262 -29 301 -27C351 -26 357 -85 444 -57S516 -58 578 -33Q724 -14 1900 -55L1900 6L160 6Z',color('95dcd8','99bcda'));
    shape('M260 0 C351 -4 362 -33 399 -27 Q451 -24 516 -57 Q541 -71 840 -30 L1200 6 L260 6Z',color('65c3c4','82adcc'));
    c.restore();
  }
  c.restore();
  c.fillStyle=gradient(horizon,floor,color('61cce3','70b4d2'),color('9be9e5','a7d3e4'),color('ccf6df','bfdfea'));
  c.fillRect(0,horizon,w,h-horizon);
  c.save();c.translate(base-span*.448,horizon+span*.022+Math.sin(t*TAU/3)*bank*1.4);
  c.scale(bank*.9,bank*.9);c.rotate(-.12+Math.sin(t*TAU/4)*.05);
  shape('M-24 0 L24 0 L17 8 L-16 8Z',color('e77e5b','bc7371'));
  shape('M0 -49 L0 -4 L-24 -4Z','#fffdf3');
  shape('M5 -38 L21 -4 L5 -4Z','#fff6d2');
  shape('M1 -52 L13 -48 L1 -45Z','#ff795b');c.restore();
  for(let i=0;i<105;i++){
    const phase=t*TAU*(1+i%3)/12+i*5;
    const x=((i*.61803)%1)*w+Math.sin(phase)*bank*6;
    const y=horizon+(i*17%91)/91*(floor-horizon)*.75;
    const len=bank*(6+(i*71%21))*(.72+Math.sin(phase)*.28);
    oval(x,y,len,bank*(1+(i%3)*.6),i%6?'#ffffff61':'#309eb926');
    if(i%9===0)shine(x,y,bank*(4+4*Math.sin(phase)),'#ffffffdf');
  }
  // Animated, scalloped edge of the foam.
  const sand=floor-span*.094;
  for(const [dy,fill] of [[-13,'#ffffff84'],[-3,'#f5ffff'],[3,gradient(sand,h,color('fff0c8','e5e4d9'),color('fff9dd','f7f5e4'))]]){
    c.fillStyle=fill;c.beginPath();c.moveTo(-5,h);
    for(let x=-4;x<=w+5;x+=4){
      const a=(x-base)/span;
      const y=sand+bank*(dy+4*Math.sin(a*27+t*TAU/6)+6*Math.sin(a*7-t*TAU/12)-6*Math.cos(a*2));
      c.lineTo(x,y);
    }
    c.lineTo(w+6,h);c.closePath();c.fill();
  }
  for(let i=0;i<75;i++){
    const x=w*((i*.92357)%1),y=sand+(h-sand)*(.18+.82*((i*i*.66172)%1));
    oval(x,y,(1+i%5)*bank,(1+i%2)*bank,i%3?'#d59b4633':'#fffef9');
  }
  c.save();c.translate(base-span*.404,floor+span*.021);c.scale(1.06*bank,.72*bank);
  shape('M0 12 Q-38 -12 -22 -17 Q-14 -29 -7 -24 Q0 -34 9 -24 Q22 -27 21 -17 Q39 -11 0 12Z',gradient(-25,8,'#ffa997','#ffdac2'),'#c67155',2.8);
  shape('M-21 -17 L-3 6 M-8 -24 L-1 5 M9 -24 L1 5 M21 -17 L3 6',null,'#fff2d9',3);c.restore();
  c.save();c.translate(base+span*.375,floor+span*.064);c.scale(bank,.68*bank);c.rotate(.24);
  shape('M0 -28Q5 -29 9 -8L28 -5Q32 0 14 7L17 26Q14 29 0 15L-17 24Q-21 23 -13 5L-28 -9Q-26 -13 -7 -10Z','#ffb167','#e18748',2.8);
  for(let i=0;i<5;i++){c.rotate(TAU/5);oval(0,-11,2,2,'#ffebac');}c.restore();
  const center=base+(sideView ? span*.04 : 0);
  const feet=center-(sideView ? span*.146 : 0);
  oval(feet,floor,span*(sideView ? .176 : .271),span*.033,'#b47c4738');
  oval(feet,floor,span*(sideView ? .113 : .184),span*.019,'#ad6c3f36');
  if(sideView) oval(feet+span*.31,floor-span*.014,span*.185,span*.014,'#b47c471b');
  if(wet>.005){
    c.save();c.globalAlpha=wet;
    for(let i=0;i<98;i++){
      const f=((i*.3636+t*(.6+i%4*.16))%1);
      const x=((i*.67849+1.1-.09*f)%1)*w,y=f*floor;
      c.strokeStyle=i%2?'#edf8ff98':'#eefdffc1';
      c.lineWidth=bank*(1.2+i%3*.6);
      c.beginPath();c.moveTo(x,y);c.lineTo(x-.005*size,y+.02*size);c.stroke();
      if(f>.85) {
        c.strokeStyle='#5298b280';c.lineWidth=bank*1.3;c.beginPath();
        c.ellipse(x,floor+(i%5-3)*10*bank,bank*95*(f-.85),bank*19*(f-.85),0,0,TAU);c.stroke();
      }
    }
    c.restore();
  }
  c.drawImage(actor,center-span/2,middle-span/2,span,span);
  c.restore();
  return {x:center,y:middle,size:span};
}

