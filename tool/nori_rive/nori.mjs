// Nori, the little weather observer. All coordinates are vector artwork.
// Regenerate with: node tool/nori_rive/nori.mjs
import {
  board, node, pivot, path as P, ellipse as E, dot as D, line as L,
  grad as G, radial as R, timeline, machine, save,
} from './vector.mjs';

const art = board('Nori', 640, 640);
const rig = {};
const ink='234374', sea='1e6191', deep='182e5a', gold='ad5a35', snow='fffffa';
const V=(y,end,...c)=>G(0,y,0,end,...c);
const stroke=(p,d,c,w=2)=>L(p,d,c,w);
function pair(parent,draw,cx=316) {
  draw(parent,0);
  draw(node(parent,null,cx*2,0,{sx:-1}),1);
}
function sparkle(p,x,y,s,color='fffdd7') {
  const q=node(p,null,x,y,{sx:s,sy:s});
  P(q,'M0 -1 Q.1 -.13 .82 0 Q.1 .1 0 1 Q-.1 .1 -.82 0 Q-.1 -.13 0 -1Z',color);
}
function star(p,x,y,size,turn=0){
  const q=node(p,null,x,y,{sx:size/20,sy:size/20,r:turn});
  P(q,'M-3 -17 Q0 -23 3 -17 L8 -9 L17 -7 Q24 -6 19 -1 L12 6 L13.5 15 Q14 22 8 19 L0 15 L-9 19 Q-15 22 -13 14 L-12 6 L-19 -1 Q-24 -6 -17 -7 L-8 -9Z',
    G(-5,-17,6,20,'fffac5','ffcf57','ff9137'),gold,2.6);
  L(q,'M-14 -4 L-6 -5 L-1 -14','ffffec',2.8);
  P(q,'M-10 14 L0 9 L10 14 L0 12Z','fff7c8');
  D(q,5,-3,1.9,'fffedf');
}
function drop(p,x,y,size,r=0,c='5bcfff') {
  const q=node(p,null,x,y,{sx:size/10,sy:size/10,r});
  P(q,'M0 -15 C-2 -10 -10 -3 -10 3 C-10 16 10 16 10 3 Q10 -3 0 -15Z',
    V(-14,11,'e5fdff',c,'2489dd'),'226aa9',1.4);
  E(q,-3,0,2.2,3.4,snow);
}
const glow=node(art,'Weather glow',0,0,{a:0});
rig.glow=glow;
E(glow,316,300,296,300,R(316,300,292,'9be9ff66','c4f6ff00'));
const root=rig.root=node(art,'Hop',0,15);

// The boots are independent of the breathing motion.
pair(root,p=>{
  P(p,'M243 503 L300 503 L296 563 L245 562Z',V(521,565,'86aada','efffff'),ink,3);
  P(p,'M231 530 Q257 526 299 531 L298 565 C315 599 219 596 216 579 Q212 562 233 551Z',
    G(220,547,295,585,'fff2a5','ffca57','ff8f40'),gold,4);
  P(p,'M217 573 C230 580 279 580 301 572 Q306 590 269 592 Q217 594 217 579Z',
    V(572,592,'517fba','265290'),ink,3);
  L(p,'M226 569 Q229 562 239 560','ffffdb',5);
  L(p,'M235 546 Q260 551 295 546','f19d46',3);
  L(p,'M235 541 Q260 546 296 541','fffcd8',3);
});
const breath=rig.breath=node(root,'Lift',0,0);
rig.tail=pivot(breath,'Whale tail',405,474,p=>{
  const fin=V(358,512,'8cf8f4','34b9ee','386bd6','284992');
  P(p,'M382 457 C435 506 509 481 517 433 C478 430 459 413 461 366 Q509 366 533 402 C549 374 581 358 613 364 C608 410 584 438 550 440 C539 519 467 542 396 523Z',fin,ink,4.2);
  P(p,'M384 493 C438 531 522 502 541 442 C529 507 471 539 398 521Z','c2f6fa');
  P(p,'M467 371 Q505 383 519 412 Q487 388 467 395Z','c9ffff80');
  L(p,'M479 375 Q494 379 500 385 M551 397 Q570 379 593 373','d5fffa',5);
  L(p,'M533 406 Q532 421 536 437 M507 427 Q521 427 527 431','2266a4',2.6);
  E(p,569,408,7,5,'c9ffffbb'); D(p,581,398,3.5,'deffff');
  L(p,'M509 467 Q518 455 521 445','83ebfc',4);
});
const coat=rig.coat=node(breath,'Raincoat',0,0);
// Navy shorts and bright waterproof cape, with a turned-up hem.
P(coat,'M207 480 Q303 456 431 480 L433 527 Q407 549 334 542 L316 532 L302 542 Q236 550 199 527Z',V(481,545,'132959','375795','628fca'),ink,4);
pair(coat,p=>L(p,'M215 521 Q251 536 292 532','9dd2f1',3));
P(coat,'M241 352 Q315 323 394 352 C421 388 423 425 463 497 Q320 551 169 497 C205 428 212 376 241 352Z',
  G(236,368,287,538,'ffc360','ffdd63','ffec98','fda641'),gold,4);
pair(coat,p=>{
  P(p,'M240 395 Q211 480 190 497 Q214 505 253 512 L279 430Z','e8814477');
  P(p,'M228 495 L244 465 L278 475 L270 511Z',V(470,511,'ffe69a','ffc55b'),'d78639',2.8);
  L(p,'M243 475 L272 483','ffffc9',3);
});
L(coat,'M184 492 Q316 535 448 492','fffddd',5);
L(coat,'M316 388 L316 523','be7436',3);
D(coat,316,510,5,'fffeef',gold,1.8);

// Whale hood. The fins, water spout and face settle on different beats.
const head=rig.head=node(breath,'Head',316,375);
const base=node(head,null,-316,-375);
pair(base,(p,i)=>{
  rig['fin'+i]=pivot(p,'Side fin '+i,155,245,q=>{
    P(q,'M162 236 C116 197 65 226 44 285 C38 310 58 321 74 307 Q95 325 111 311 C131 320 154 300 161 278Z',
      G(85,226,135,320,'79edff','3fa8f6','3978d7','3158b8'),ink,4);
    P(q,'M44 289 Q73 322 146 267 Q131 325 109 309 Q92 321 74 304 Q43 321 44 289Z','3b61c055');
    L(q,'M75 306 Q88 294 92 274 M111 311 Q124 293 125 275 M130 226 Q153 255 146 274','2a6eb5',2.6);
    L(q,'M63 266 Q82 231 111 232','d7fffb',6);D(q,59,275,3,'cefbfe');
    E(q,104,253,6,4,'d4ffff9a');D(q,117,247,3,'d4ffff9a');
  });
});
rig.spout=pivot(base,'Splash',312,98,p=>{
  P(p,'M311 101 C302 70 278 78 266 55 C258 28 293 30 291 47 Q286 45 284 50 Q309 56 315 84 C316 32 357 18 368 42 C377 60 354 73 345 56 C353 58 357 46 347 47 Q326 49 321 102Z',
    V(34,97,'ffffff','b5f9ff','52c9f8'),sea,3.4);
  L(p,'M320 75 Q332 32 354 36 M278 57 L286 62','ffffff',3.2);
  D(p,246,56,6,'b1f7ff','389bd7',2);
  drop(p,384,64,7,.62);
});
const hood='M121 245 C124 155 201 81 316 81 C432 81 504 148 511 245 C520 359 448 416 316 414 C173 416 113 360 121 245Z';
P(base,hood,G(249,90,357,408,'99efff',[.31,'55c6ff'],[.64,'438df1'],'3457bc'),ink,4.6);
P(base,'M133 205 C170 121 217 94 321 85 C227 84 153 143 133 205Z','d2ffff');
P(base,'M461 137 C551 261 477 395 355 406 C534 380 526 226 461 137Z','4655ba88');
P(base,'M132 258 C153 354 208 378 314 390 Q207 409 153 340 Q130 302 132 258Z','214fb666');
L(base,'M144 198 Q165 130 250 106','84e9ff',5);
P(base,'M179 148 Q213 105 277 100 Q219 120 194 149 Q177 161 179 148Z','e9ffff');
E(base,177,164,5,7,'cefdff'); E(base,242,125,7,3.5,'b9f8ff');
L(base,'M425 117 Q458 134 478 168','b2f6ff',3.2);
pair(base,p=>{
  E(p,214,157,11.5,14.5,V(145,172,'132e61','275288'));
  E(p,210.5,151,3.8,5.4,snow);D(p,217,164,2.2,'afdfff');
  E(p,193,176,13.5,5.7,'fbaeb6');
  L(p,'M186 177 L189 173 M193 178 L196 174','ffded5',1.7);
  L(p,'M157 212 Q168 197 176 194 M153 225 Q162 213 170 210','2174b7',3);
});
L(base,'M293 145 Q303 152 316 145 Q329 152 339 145',ink,3.4);
D(base,448,155,4.3,'d9ffffa8'); D(base,456,164,2.6,'e8ffffd9');
// Padded lining.
const rim='M149 282 C151 198 211 164 316 164 C417 164 483 198 483 283 C483 363 422 402 316 402 C210 402 149 356 149 282Z';
P(base,rim,V(164,405,'214d8d','10366f','172356'),ink,4);
const cavity='M151 288 C152 201 228 169 316 169 C402 169 480 198 481 285 C481 359 423 403 316 403 C210 403 151 360 151 288Z';
P(base,cavity,V(171,403,'f4ffff','ffffff','c1e9ff'),ink,3.2);
P(base,'M164 291 C166 225 211 180 316 180 C419 180 466 225 468 291 C471 357 397 393 316 393 C227 393 162 359 164 291Z',V(180,393,'214578','163960','253269'),sea,3);
L(base,'M197 221 Q230 177 317 176 M353 179 Q416 187 433 214','ffffff',4.6);
pair(base,p=>{
  L(p,'M147 296 Q151 331 184 357','66cffb',3);
  L(p,'M130 238 Q128 251 130 264','bdfcff',3.7);
});

// Round face and soft cheek bloom, framed by a sea-glass bob.
P(base,'M186 294 C183 227 229 197 316 197 C399 197 451 229 446 294 C444 360 394 387 316 387 C239 387 189 357 186 294Z',
  V(240,387,'ffbd9f','ffebd9','fff2e0','ffdfc5'),'763c50',3.3);
P(node(base,'Shade',0,19,{sy:.9}),'M193 297 Q222 291 250 256 Q254 266 251 283 Q290 275 314 246 Q315 263 302 273 Q338 269 361 241 Q387 276 430 277 L442 292 Q442 217 328 207 Q200 200 193 297Z','db705556');
pair(base,p=>{
  E(p,233,346,32,21,R(233,346,30,'fa8079b5','ff98935a','ffa99700'));
  L(p,'M217 348 L221 342 M227 350 L231 343 M237 349 L241 343','e3726e',2.35);
  L(p,'M217 339 L224 338','fff4dd',2);
});
E(base,316,329,3.7,1.75,'f7b194');D(base,314,327,1.4,'fffaf4');


// Eyelids and iris glints are separate from the reaction eyes.
const normal=rig.normal=node(base,'Curious');
const smiling=rig.smiling=node(base,'Closed smile',0,0,{a:0});
const blinking=rig.blinking=node(normal,'Blink arc',0,0,{a:0});
const eyes=rig.eyes=node(normal,'Lids',316,313);
const open=node(eyes,null,-316,-313);
pair(base,p=>L(p,'M237 269 Q249 260 264 266','983e46',3.5));
pair(open,(p,i)=>{
  P(p,'M210 301 C210 273 244 264 266 280 C280 292 277 322 262 332 C242 345 206 333 210 301Z',
    V(275,336,'acb5d6','fffdf7','ffffff'),'752f4e',2.5);
  const iris=rig['iris'+i]=node(p,'Gaze '+i,0,0);
  E(iris,245,304,26.3,30.8,V(274,335,'191e50',[.25,'283f8c'],[.63,'009ec9'],[.88,'4ce8de'],'ddffdf'),deep,2);
  E(iris,245,300,15.5,22.5,V(277,321,'131938','16478b'));
  P(iris,'M221 315 Q227 333 249 331 Q263 328 268 313 Q254 322 250 315 Q239 330 221 315Z','8ffff277');
  L(iris,'M232 322 Q249 336 263 317','cbfff6',2.9);
  L(iris,'M226 314 L230 317 M260 317 L263 313 M248 328 L248 325 M254 326 L257 323','effff5',1.6);
  E(iris,236-i*3,290,9.5,11.3,'fffefe');
  E(iris,254-i*4,283,3.9,3.6,'b8ebff');
  sparkle(iris,256,312,7.2,'fffed8');
  D(iris,228,311,3.1,'fdfff9');
  D(iris,263,302,1.9,'ffffff');
  P(p,'M209 317 Q199 291 216 280 Q221 272 215 264 Q223 266 227 273 Q258 259 275 287 Q278 293 276 299 C266 267 218 271 214 305 L212 320Z',deep);
  P(p,'M217 280 Q201 281 195 272 Q195 286 211 291 Q198 294 196 289 Q202 303 215 299Z',deep);
  L(p,'M223 275 Q238 267 250 271','494679',2);
  L(p,'M229 337 Q236 340 244 339','9c4254',1.9);
});
pair(blinking,p=>L(p,'M211 306 Q240 332 270 307','302552',6));
pair(smiling,p=>{
  L(p,'M214 315 Q237 278 271 311',deep,9);
  L(p,'M218 310 L206 306',deep,3.6);
  L(p,'M220 326 Q240 331 253 324','e7797d',2.4);
});
const mouth=rig.mouth=node(base,'Mouth',316,348,{sy:.02,a:0});
P(mouth,'M-17 -3 Q0 2 17 -3 C15 22 -13 22 -17 -3Z',V(-4,17,'7e3350','b9455c','ed7975'),'70344d',3);
P(mouth,'M-11 7 Q0 0 11 7 Q3 19 -7 12Z','ff9694');
L(mouth,'M-5 7 Q-1 5 3 6','ffb9ab',2);
rig.lip=node(base,'Grin');
L(rig.lip,'M302 345 Q305 353 316 347 Q326 353 330 345','763447',3.6);

// Teal bob. The two curls can swing independently as the hood tips.
const hair=G(270,180,343,293,'152954','244677','366b9f','4599b5');
const shine='7bcfe4';
pair(base,(p,i)=>{
  rig['lock'+i]=pivot(p,'Curl '+i,192,259,q=>{
    P(q,'M184 237 Q159 267 168 306 C177 346 131 359 163 400 Q158 379 173 378 C170 402 184 420 208 418 Q196 405 213 390 Q215 404 230 404 Q218 390 222 367 C207 339 206 324 210 296 Q208 239 184 237Z',
      V(249,416,'182d62','315884',[.62,'268eb1'],'7cebdc'),deep,3.6);
    P(q,'M192 297 C203 329 184 349 180 361 Q183 337 180 328Z','184374');
    P(q,'M172 353 C152 377 170 372 194 353 L191 367 L204 359 L199 370 L216 361 Q207 352 205 337 Q193 344 189 341 L184 351Z','9beef08c');
    L(q,'M181 328 C180 348 164 359 164 371 M202 367 Q184 393 196 409','284675',2.1);
    L(q,'M171 374 Q170 364 181 354 M183 395 Q181 384 187 378','b5f3e4',3.1);
  });
});
const fringe=node(base,'Fringe',0,17.9,{sy:.9});
P(fringe,'M176 304 C151 207 259 170 346 184 C428 193 466 227 454 305 Q445 289 421 269 Q425 281 430 286 Q378 277 356 230 Q343 268 299 270 Q315 252 315 237 Q291 268 242 279 Q253 262 251 246 Q228 278 200 289 L201 271Z',hair,deep,3.4);
P(fringe,'M176 260 C212 189 274 191 322 198 C355 197 393 199 437 224 C397 181 321 177 263 189 Q187 206 176 260Z','15336588');
P(fringe,'M179 258 C232 202 332 184 421 227 L431 241 Q414 231 399 232 L388 222 L387 229 L366 217 L359 224 Q345 218 330 221 L319 217 L312 225 L302 218 Q292 218 282 228 L278 222 L265 232 L259 226 Q240 234 225 247 L225 238 L209 252 L205 248Z','69bfd792');
L(fringe,'M210 240 Q221 229 237 223 M332 210 Q348 209 360 212 M374 214 L382 216','a8e4f0',4.8);
L(fringe,'M191 269 Q204 235 229 216 M236 258 Q259 232 270 202 M265 266 Q282 242 289 200 M309 246 Q334 218 330 194 M322 264 Q342 250 345 218 M364 230 Q377 257 397 266 M400 209 Q437 231 441 265','143364bb',2.1);
P(fringe,'M215 274 Q249 239 254 220 Q245 258 215 274 M261 272 Q286 250 303 229 Q292 255 261 272 M323 262 Q345 246 350 226 Q340 257 323 262Z',shine+'75');
L(fringe,'M266 240 L270 237 M243 240 L248 235 M322 231 L326 225','ace6f0',3.2);
star(base,407,240,23,.19);
D(base,438,255,7,'f6f4c2','7a5347',2);
D(base,435.5,253,2.1,snow);

// Collar, sleeves, arms and a tiny cloud the presenter can lift.
const bundle=rig.bundle=node(breath,'Arms',0,0);
pair(bundle,p=>{
  P(p,'M224 380 Q250 414 316 411 L315 433 C278 439 241 427 224 407 Q213 400 224 380Z',V(388,437,'7ddff6','3482cc','314fa0'),ink,3);
  L(p,'M229 401 Q247 421 292 424','a9eeff',3.5);
  P(p,'M223 399 C191 404 165 442 169 473 C174 500 211 501 240 482 L255 444 Q230 433 231 409Z',G(182,413,247,481,'fff3ad','ffce50','e6843d'),gold,3.6);
  L(p,'M179 457 Q188 426 208 417','ffffda',6);
  P(p,'M172 469 Q202 493 235 456 L237 479 Q190 514 172 469Z','bd654344');
  L(p,'M206 436 Q196 440 189 452','e4893e',2);
});
D(bundle,316,420,12,'ffb535',gold,3);D(bundle,316,420,7,'ffe792');
const cloud=rig.cloud=node(bundle,'Cloud buddy',316,464);
E(cloud,1,31,76,13,R(0,30,76,'6c441e4f','6c441e00'));
const wool='M-49 31 C-96 34 -99 -19 -57 -19 C-54 -52 -11 -58 5 -34 C25 -53 55 -36 56 -17 C96 -21 98 30 59 32 Q45 43 25 35 Q9 49 -14 36 Q-40 43 -49 31Z';
P(cloud,wool,V(-48,42,'ffffff','fffefe','d6f6ff','98d4f2'),ink,3.6);
L(cloud,'M-72 -6 Q-65 -13 -55 -12 M-49 -24 Q-42 -39 -25 -39','ffffff',6.2);
const cloudEyes=rig.cloudEyes=node(cloud,'Little eyes');
pair(cloudEyes,p=>{
  E(p,-22,-1,4.4,6.6,ink);D(p,-23.5,-3,1.65,snow);
  E(p,-35,8,8,3.9,'ffb2a9');
},0);
L(cloud,'M-6 6 Q0 14 6 6',ink,2.7);
const cloudSmile=rig.cloudSmile=node(cloud,'Little smile',0,0,{a:0});
pair(cloudSmile,p=>L(p,'M-29 1 Q-22 -9 -15 1',ink,3.6),0);
pair(bundle,p=>{
  P(p,'M225 443 Q208 445 202 470 Q202 489 222 490 Q233 490 245 475 Q240 449 225 443Z',V(447,488,'86e6fa','3488d2'),ink,3);
  L(p,'M213 465 L210 476 M219 472 L215 483','c0f6ff',2.6);
  P(p,'M220 469 C219 451 233 441 248 451 Q260 454 262 462 Q263 468 256 470 Q261 478 249 484 Q229 489 220 469Z',
    V(448,488,'fff6de','ffd8b6','f5a58c'),'7c4145',3.3);
  L(p,'M251 463 Q245 456 239 458','eb9e77',2);
});
rig.sun=pivot(bundle,'Glimmer',415,439,q=>star(q,416,442,16,.3));
const rain=rig.rain=node(root,'Shower',0,0,{a:0});
const fun=rig.fun=node(root,'Sparkles',0,0,{a:0});
for(const [i,[x,y,s]] of [[83,400,13],[557,250,15],[88,185,21],[501,122,13],[165,88,9],[546,182,9],[125,427,7]].entries()){
  const q=rig['spark'+i]=node(fun,'Pop '+i,x,y);
  if(i%3===2)star(q,0,0,s,.2);
  else sparkle(q,0,0,s*1.4,i%2?'ffffff':'ffcf49');
}
const drops=[[85,120,10],[147,75,7],[452,43,10],[570,105,8],[608,223,12],[40,340,9],[114,410,12],[501,503,10],[257,500,7],[372,498,6],[316,513,8]];
drops.forEach(([x,y,s],i)=>{
  const p=rig['rain'+i]=node(rain,'Drip '+i,x,y);
  drop(p,0,0,s,.18);
});
const wet=rig.wet=node(base,'Beads',0,0,{a:0});
drop(wet,163,207,10,.25); drop(wet,450,148,8,-.4);drop(wet,481,298,9,-.12);
E(wet,399,117,5,3,'ccffff');
const twinkle=rig.twinkle=node(base,'Glint',407,240);
sparkle(twinkle,7,-12,13,'fffff9');
sparkle(twinkle,20,-1,5,'fffbd5');


// All motion is encoded on the artboard, including the overlapping states.
const K = v=>[[0,v]];
const tau = Math.PI*2;
const wave = (period,delay=0)=>f=>Math.sin((f-delay)*tau/period);
function sample(frames,func,stride=5) {
  const keys=[];
  for(let f=0;f<frames;f+=stride)keys.push([f,func(f)]);
  keys.push([frames,func(frames)]);
  return keys;
}
function smooth(keys) {
  const result=[keys[0]];
  for(let i=1;i<keys.length;i++){
    const [f,v]=keys[i-1], [g,w]=keys[i];
    const parts=Math.min(9,Math.ceil((g-f)/3));
    if(v!==w) for(let p=1;p<parts;p++){
      const frame=Math.round(f+p/parts*(g-f));
      const t=(frame-f)/(g-f);
      result.push([frame,v+(w-v)*t*t*(3-2*t)]);
    }
    result.push(keys[i]);
  }
  return result;
}
const idle=timeline('Breathe',360);
const pulse=(scale,period,phase=0,base=0)=>sample(360,f=>base+scale*wave(period,phase)(f));
idle.add(rig.breath,{y:pulse(3.8,180,14,-3.5)})
    (rig.head,{y:pulse(3,180,23,375),r:pulse(.037,360,-18)})
    (rig.tail,{r:pulse(.178,120,5,-.02),sy:pulse(.036,120,25,1)})
    (rig.spout,{r:pulse(.086,180,45),sy:pulse(.093,120,4,1)})
    (rig.fin0,{r:pulse(.09,180,18)})
    (rig.fin1,{r:pulse(.09,180,33)})
    (rig.lock0,{r:pulse(.052,180,49)})
    (rig.lock1,{r:pulse(.044,180,80)})
    (rig.cloud,{r:pulse(.051,180,57),y:pulse(2.4,180,30,464)})
    (rig.twinkle,{a:smooth([[0,.2],[23,.95],[47,.15],[130,0],[143,1],[168,.3],[220,.15],[244,.85],[300,.1],[360,.2]])})
    (rig.eyes,{
      sy:smooth([[0,1],[77,1],[82,.06],[85,.06],[92,1],[222,1],[226,.05],[230,.05],[236,1],[248,1],[252,.04],[255,.04],[262,1],[360,1]]),
      a:[[0,1],[79,1],[81,0],[86,0],[89,1],[223,1],[225,0],[231,0],[233,1],[249,1],[251,0],[256,0],[259,1]]
    })
    (rig.blinking,{a:[[0,0],[79,0],[82,1],[85,1],[89,0],[223,0],[226,1],[230,1],[233,0],[249,0],[252,1],[255,1],[259,0]]});
for(let i=0;i<2;i++) {
  idle.add(rig['iris'+i],{
    x:smooth([[0,0],[32,0],[41,2.5],[79,2.5],[86,0],[156,0],[164,-2.8],[222,-2.8],[232,0],[360,0]].map(([f,x])=>[f,i?-x:x])),
    y:smooth([[0,0],[34,0],[43,-1.5],[78,-1.5],[90,0],[156,0],[164,.7],[222,.7],[232,0],[360,0]])});
}
const quiet=timeline('Quiet',60);
quiet.add(rig.mouth,{a:K(0),sy:K(.02),sx:K(1)})(rig.lip,{a:K(1)});
const talk=timeline('Forecast',144,false);
const sounds=[[0,0],[5,.98],[10,.58],[14,.24],[21,.78],[28,.2],[36,.96],[45,.05],[54,0],[58,.52],[63,.95],[71,.56],[77,.28],[83,.68],[87,.12],[94,.86],[100,.04],[106,0],[112,.91],[118,.37],[124,.95],[132,.63],[139,0],[144,0]];
talk.add(rig.mouth,{
  sy:smooth(sounds),sx:smooth(sounds.map(([f,n])=>[f,.76+.32*n])),
  a:sounds.map(([f,n])=>[f,Math.min(1,6*n)])
})(rig.lip,{a:sounds.map(([f,n])=>[f,Math.max(0,1-6*n)])});

const calm=timeline('Steady',60);
calm.add(root,{x:K(0),y:K(15)})
    (rig.bundle,{y:K(0)})
    (rig.cloudEyes,{a:K(1)})
    (rig.cloudSmile,{a:K(0)})
    (rig.normal,{a:K(1)})
    (rig.smiling,{a:K(0)})
    (rig.fun,{a:K(0)});
const poke=timeline('Delighted',92,false);
poke.add(root,{
  y:smooth([[0,15],[7,21],[20,-9],[25,-9],[39,19],[47,10],[60,15],[92,15]]),
  x:smooth([[0,0],[9,-4],[20,6],[38,-3],[49,2],[64,0],[92,0]])
})(rig.bundle,{y:smooth([[0,0],[8,7],[26,-14],[37,-10],[45,0],[56,-5],[79,0]])})
  (rig.normal,{a:[[0,1],[6,1],[9,0],[58,0],[63,1]]})
  (rig.smiling,{a:[[0,0],[6,0],[9,1],[58,1],[63,0]]})
  (rig.cloudEyes,{a:[[0,1],[13,1],[15,0],[49,0],[52,1]]})
  (rig.cloudSmile,{a:[[0,0],[13,0],[15,1],[49,1],[52,0]]})
  (rig.fun,{a:smooth([[0,0],[6,0],[15,1],[42,1],[72,0]])});
for(let i=0;i<7;i++){
  const x=[83,557,88,501,165,546,125][i], y=[400,250,185,122,88,182,427][i];
  const start=5+(i*5)%13;
  const size=smooth([[0,.01],[start,.01],[start+13,1.28],[start+22,.82],[start+34,1],[74,.01]]);
  poke.add(rig['spark'+i],{sx:size,sy:size,
    r:smooth([[0,-.7],[62,.35]]),
    x:smooth([[0,x+(316-x)*.28],[44,x],[74,x+(x-316)*.09]]),
    y:smooth([[0,y+80],[35,y+12],[74,y-31]])});
}
const dry=timeline('Sunshine',60);
dry.add(rain,{a:K(0)})(wet,{a:K(0)})(rig.glow,{a:K(0)})(rig.sun,{a:K(1)});
const shower=timeline('Drizzle',120);
shower.add(rain,{a:K(1)})(wet,{a:K(1)})(rig.glow,{a:K(1)})(rig.sun,{a:K(0)});
drops.forEach(([x,y],i)=>{
  const distance=i>7?55:95,repeat=i>7?40:60;
  const fall=f=>((f+i*17)%repeat)/repeat;
  shower.add(rig['rain'+i],{
    y:sample(120,f=>y+distance*fall(f),2),
    x:sample(120,f=>x-distance*.19*fall(f),2),
    a:sample(120,f=>Math.max(0,Math.min(1,(fall(f)-.08)*5,(.9-fall(f))*4)),2)});
});
machine('Weather',{Talk:'trigger',Poke:'trigger',Rain:'bool'},[
  ['Idle',idle],
  ['Mouth',quiet,talk,'Talk'],
  ['Reaction',calm,poke,'Poke'],
  ['Weather',dry,shower,'Rain',200],
]);
save(new URL('./nori.riv',import.meta.url));

