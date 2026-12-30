// 云团 · White dragon. Drawn in front-view coordinates of the supplied
// 1048 × 538 turnaround. See NOTICE.txt for sources and adaptation notes.
import {
  board, node, clip, path as P, ellipse as E, dot as D, line as L,
  grad as G, radial as R, timeline, save,
} from '../nori_rive/vector.mjs';
import {
  joints, star, ease, wave, weatherArt, speechTracks, reaction, weatherMachine,
} from '../nori_rive/weather.mjs';

const art=board('Puff',540,540);
node(art,'GPT 娘 · Character concept ZipZipPipe · Adaptation Flutter Weather · See NOTICE.txt');
const stage=node(art,'Front view',46,-1.5,{sx:1.04,sy:1.04});
const {j,group}=joints();
const V=(y,v,...stops)=>G(0,y,0,v,...stops);
const H=(x,u,...stops)=>G(x,0,u,0,...stops);
const ink='453857', line='615178', veil='8576ac', lilac='a79ad1';
const gold=(y,v)=>V(y,v,'fff5ac','fabe4b','d8823a','fff4be');
const pearl=(y,v)=>V(y,v,'bfb5e1','f3efff','fffcff','f2f0ff','c6bce4');
const moon=(y,v)=>V(y,v,'7e6dbe','b9a7ec','e8ddff','c3b6f7','9080d2');
const glow=(q,x,y,r,c)=>D(q,x,y,r,R(x,y,r,c,c.slice(0,6)+'00'));
function bead(q,x,y,r) {
  D(q,x,y,r,R(x-r*.36,y-r*.48,r*1.32,'ffffff','fbfcff','d5ccfa','9383c3','ede6ff'),line,Math.min(.72,r*.37));
}
function crystal(q,x,y,r) {
  const s=node(q,null,x,y,{sx:r,sy:r});
  P(s,'M0 -1 L.8 -.4 L.67 .56 L0 1 L-.67 .56 L-.8 -.4Z',
    V(-1,1,'f4e4ff','966def','6041b7','b895ff'),ink,.1);
  P(s,'M0 -1 L-.8 -.4 L-.29 .4 L.34 -.31Z','f2eaffaa');
  P(s,'M0 1 L.67 .56 L.8 -.4 L.03 .3Z','9677ef');
  P(s,'M-.67 .56 L0 1 L.03 .3Z','e1ebff');
  D(s,-.25,-.5,.16,'ffffff');
}
// Pointed ice crystals and pearls replace the knotted emblems.
function snowJewel(q,x,y,r) {
  const s=node(q,null,x,y,{sx:r,sy:r,r:.16});
  for(let i=0;i<6;i++) {
    const f=node(s,null,0,0,{r:i*Math.PI/3});
    P(f,'M-.12 -.23 L-.29 -.68 L-.14 -.66 L0 -1 L.14 -.66 L.29 -.68 L.12 -.23Z',
      V(-1,-.19,'ffffff','ebe9ff','ae97db','755cc4'),line,.057);
    P(f,'M0 -.89 L.09 -.53 L0 -.34 L-.08 -.53Z','ffffff');
    bead(f,.302,-.5,.082);
  }
  D(s,0,0,.41,V(-.42,.42,'fffaff','b8b4ea','ffffff'),ink,.057);
  crystal(s,0,0,.347);
}
const root=group(stage,'Bounce');
const torso=group(root,'Breath',216,366);
const nod=group(torso,'Nod');
const head=group(group(nod,'Lift'),'Head',215,297);

// The tapering tail moves at its root. All scales are clipped to the same
// contour, including where the curled tip sweeps behind the train.
const flick=group(root,'Flick',147,410);
const tail=group(flick,'Tail',137,421);
const silhouette=node(tail,'Tail outline');
P(silhouette,'M130 378 C118 400 112 447 69 441 C51 438 49 420 55 405 Q57 398 50 405 C18 439 53 494 115 472 Q158 456 167 401Z',
  G(77,419,91,474,'8373b3','c0b6eb','eceaff','d2c7f6','a093ce'),ink,2);
const scales=node(tail,'Scales');
clip(scales,silhouette);
for(let i=0;i<8;i++){
  const s=node(scales,null,57+i*11,455-Math.pow(i-2,2)*1.32,{r:.52-i*.21});
  for(let k=-2;k<=2;k++){
    const b=node(s,null,Math.abs(k)%2*4,k*10,{sx:1+i*.04});
    P(b,'M-5 -5 Q-17 0 -5 6 L3 6 Q-4 0 3 -5Z',
      V(-6,6,'ffffff8c','f6efff28','8878c72f'),'8675b73d',.82);
  }
}
P(tail,'M54 404 C32 447 71 458 106 431 Q77 453 57 438 Q44 425 54 404Z',
  V(407,446,'d2c7f6','fffcff','ffffffe3'));
P(tail,'M42 429 C47 469 88 479 126 459 Q99 482 67 472 Q41 462 42 429Z',
  V(428,471,'8271b331','998aca78','c5b8ee81'));
star(tail,62,449,5.1,'ffffff');
D(tail,69,451,1.8,'ffffff');

const back=group(head,'Back hair',215,186);
P(back,'M84 201 C71 258 107 251 65 289 Q36 305 58 334 Q71 347 56 380 Q62 392 77 385 Q80 416 112 411 Q173 441 203 419 Q268 442 322 414 Q358 424 366 388 L367 340 Q406 308 364 285 Q344 269 346 214 C359 135 276 83 211 87 C136 86 85 150 84 201Z',
  V(209,430,'a69acb','998cc9','b8aee0','b2a6de','8e80bf'),ink,1.97);
P(back,'M115 239 Q162 269 290 225 L326 332 Q297 327 283 406 L213 414 L119 373 Q148 306 115 239Z',
  R(221,335,119,'635997','8c80bd','b09cda'));
P(back,'M143 283 Q174 293 156 335 Q164 328 170 299 Q176 326 148 350Z M269 286 Q286 280 286 319 L281 335 L274 316 Q270 300 264 296Z',
  V(288,340,'54498269','eee3ff74','cabbeb30'));
for(const side of [-1,1]){
  const strands=group(back,'Lock'+side,216+side*118,224);
  const q=node(strands,null,216,0,{sx:side});
  P(q,'M113 206 C163 216 141 260 141 272 Q142 280 162 293 C185 309 174 329 159 335 Q183 301 135 295 Q162 323 143 345 Q165 356 157 380 Q168 399 139 393 Q141 404 150 403 Q141 412 127 402 Q115 419 96 415 Q106 410 95 397 C117 372 99 331 96 313 Q130 297 113 206Z',
    V(208,411,'d6d2f1','fffaff','f7f2ff','cec5ec','e8defa','fffbff'),line,1.84);
  P(q,'M135 245 C120 277 158 293 165 300 Q143 282 146 316 L111 310 Q140 298 129 277Z',
    V(247,316,'fffaff','f6f0ff','cfc8f0'));
  P(q,'M135 299 C177 297 187 327 151 340 Q164 329 165 320 Q163 311 135 299Z',
    pearl(299,340),line,1.33);
  P(q,'M108 318 Q154 318 134 363 C126 379 137 404 158 390 Q142 410 124 393 Q115 406 122 410 Q110 415 101 406 Q96 414 86 413 C111 404 74 345 108 318Z',
    G(98,375,141,399,'a193d2','b7aae2','e1d8f8','fffaff'),line,1.24);
  P(q,'M86 325 Q131 324 129 360 Q126 401 149 391 Q140 400 127 391 Q114 380 122 355 Q108 392 119 403 Q104 400 110 362Z',
    V(326,404,'8171b088','b1a1d988','f9edff94'));
  L(q,'M143 247 Q148 255 140 269 M134 368 Q126 398 149 393 M106 387 Q111 402 119 397 M144 294 Q133 287 130 267','887ebc86',1.16);
}

// Small wings sit between the hair and sleeves. The leading spar and two
// ribs fan out at the shoulder and narrow as the wings fold.
for(const side of [-1,1]){
  const flap=group(torso,'Flap'+side,216+side*55,344);
  const wing=group(flap,'Wing'+side,216+side*55,344);
  const q=node(wing,null,216,0,{sx:side});
  P(q,'M43 339 Q101 338 97 309 C93 305 94 298 101 301 Q167 320 174 363 Q151 335 127 367 Q109 347 93 368 Q86 355 60 367Z',
    G(112,304,99,367,'dcd5fa','c0b1e2','ae9dd5','c6b9e9','f5edff'),ink,1.85);
  P(q,'M50 345 Q99 340 99 311 Q106 327 95 362 Q100 334 101 320 Q98 338 50 349Z','f7f5ffb5');
  P(q,'M99 309 Q121 315 128 365 Q119 328 103 318 Q114 340 109 351 Q109 331 99 309Z',
    G(105,313,124,351,'faf9ff','e5e0ff','ebe1ff'));
  P(q,'M101 305 Q161 327 170 357 Q151 332 132 332 Q163 347 162 351 Q142 341 129 358 Q126 330 101 305Z',
    V(306,353,'e5deff','b0a1db','9b8bc67f','b4add375'));
  L(q,'M169 353 Q155 322 100 303 Q99 329 74 336','f8f5ff',2.8);
  L(q,'M127 362 Q123 326 103 311 M101 317 Q103 343 93 363','8171bc9e',1.14);
  P(q,'M103 304 Q135 314 145 327 Q114 309 103 309Z','ffffff80');
  bead(q,99,304,3.1);
}

// High-low dress. The translucent train hangs behind the legs, and the
// nearest folds turn back onto the front of the skirt.
const hem=group(torso,'Train',215,359);
P(hem,'M166 359 L260 353 C298 425 318 438 324 478 Q296 488 260 480 L255 462 L169 461 L157 481 Q123 489 106 477Z',
  G(180,396,228,489,'77669e','8172ae','a599cc','d1c8ed'),line,1.8);
for(const side of [-1,1]){
  const folds=group(hem,'Flounce'+side,215+side*45,362);
  const q=node(folds,null,215,0,{sx:side});
  P(q,'M41 370 Q54 383 110 425 L102 436 L119 454 L111 462 L122 473 Q117 484 86 482 L73 484 Q74 471 57 457 Q67 446 52 426Z',
    H(58,121,'b1a0d7','e4dcf6','fffaff','d5c9ec','ffffff'),line,1.8);
  P(q,'M59 385 C76 400 100 414 111 429 L103 437 L109 443 L97 454 L105 471 L96 480 L87 481 Q75 452 74 441Z',
    V(385,483,'c9b7e7','fffaff','e7def8','faf7ff','e4d9fb'));
  P(q,'M79 443 L92 457 L83 455 L95 480 L73 465 L67 440Z M99 439 L103 436 L110 446 L116 453 L99 445 L90 455 L104 433Z',
    V(435,478,'9986ce93','b2a6dd63','a390d9b9'));
  L(q,'M86 432 Q93 436 103 437 M111 462 L101 461 M82 459 L90 474 L88 480','a696c798',1.15);
}
function trim(q,x,y,count,spacing,h,angle=0){
  const strip=node(q,null,x,y,{r:angle});
  for(let i=0;i<count;i++){
    const n=node(strip,null,i*spacing,Math.sin(i*.45)*.7,{sx:spacing/8,sy:h/8});
    P(n,'M-4 0 L4 -1 L5 5 Q5 10 0 8 Q-4 9 -5 5Z',H(-4,5,'b6a7d8','fcfbff','f2edff','d7cdf6'),veil,.8);
    L(n,'M-3 2 L-3 5 Q-1 8 2 6','fdfcff',.91);
  }
}
for(const side of [-1,1]){
  const x=219+side*25;
  const leg=group(root,'Step'+side,x,430);
  const q=node(leg,null,x,0,{sx:side});
  P(q,'M-20 410 L20 410 Q26 431 17 456 L14 480 L-15 480 L-17 462 Q-23 447 -20 410Z',
    G(3,415,-4,466,'d09287','f3cabc','fff3e9','fffaf1','f9d1bd'),'8a535b',1.55);
  P(q,'M-17 438 Q3 431 20 436 L17 459 Q-1 467 -17 459Z',
    H(-17,18,'c5b9de','fffaff','f8f4ff','e3ddfa'),line,1.13);
  P(q,'M-17 436 Q-6 439 18 433 L17 446 Q2 450 -17 448Z','b8aad690');
  trim(q,-15,435,6,6,6.5,-.01);
  L(q,'M-16 443 Q2 447 17 442','b2a3d9',1.8);
  P(q,'M-16 460 Q0 457 16 460 Q26 473 17 486 Q13 495 -10 490 Q-20 488 -16 460Z',
    V(459,491,'bbaede','d3c8e9','fffaff','e8e1fa','a58ec1'),ink,1.84);
  P(q,'M-15 474 Q-18 487 -8 489 L13 487 Q20 483 15 474 Q3 467 -15 474Z',
    V(473,489,'c5b5e1','f7f0ff','ffffff','e2ddfa'));
  L(q,'M-15 485 Q1 490 17 484','a697c8',1.45);
  trim(q,-14,458,6,5.55,7,.018);
  snowJewel(q,1,471,10.45);
  E(q,7,482,5.8,1.8,'ffffff');
}
const skirt=group(torso,'Skirt',214,367);
P(skirt,'M179 348 Q217 364 253 349 L279 427 Q281 443 256 443 Q242 449 219 441 L210 431 L189 425 L158 429Z',
  H(169,278,'b0a1d1','ebe5fa','ffffff','e8e0fa','fffaff','efe9f9','b6a5da'),line,1.8);
P(skirt,'M185 354 Q190 405 212 422 L204 391 L225 416 Q212 380 211 363Z M236 364 Q258 395 253 432 Q264 407 257 381Z',
  V(355,435,'9487c2aa','c6bee357','eee3fa35'));
P(skirt,'M181 363 Q196 381 208 419 Q176 413 167 426Z',V(369,425,'b7acd8','ebe7fe','faf7ff'));
P(skirt,'M195 370 Q213 379 245 377 Q248 402 267 425 L263 440 Q230 448 211 436 Q196 423 195 370Z',
  G(210,407,258,393,'f5f0ff','fffefc','f3f0ff','dbd2f1'));
trim(skirt,216,435,7,8.3,7,.001);
L(skirt,'M195 371 C197 405 214 442 218 433 M223 434 Q233 438 261 433 M248 393 Q253 422 257 427','b6abdbb3',1.16);
L(skirt,'M199 381 Q205 409 211 414 M229 430 Q238 402 232 389','ffffff',1.7);
for(const side of [-1,1]){
  const q=node(skirt,null,215,0,{sx:side});
  P(q,'M41 358 C65 374 83 400 108 426 L95 442 L93 459 L83 453 L82 464 L71 452 L69 440 L62 434 L62 424 L43 411Z',
    G(42,395,88,432,'a999d8','ebe9ff','fffaff','d8d0f4','fffffc'),veil,1.48);
  P(q,'M49 366 Q64 392 96 433 Q79 416 73 418 L77 439 L58 422Z M84 432 L94 450 L93 436 L108 426Z',
    V(385,437,'c7b9ed80','c9b9ec8a','ae99d66f'));
  L(q,'M50 373 Q63 394 69 423 L87 445 M77 408 L98 427 L95 433','ffffff',1.65);
}

// Arms are attached beneath the fitted bodice. The sleeve opening covers
// the wrist so that the fingers can tilt as Puff lifts her arms.
for(const side of [-1,1]){
  const arm=group(torso,'Arm'+side,216+side*29,314);
  const q=node(arm,null,216,0,{sx:side});
  P(q,'M13 307 Q33 301 45 316 Q58 330 60 351 L40 356 L24 334Z',
    G(34,329,53,313,'ffdecb','fff9ef','f8d2c1','d68579'),'83525e',1.42);
  const hand=group(q,'Wrist'+side,78,374);
  P(hand,'M66 371 Q75 365 84 371 L94 380 C99 386 96 395 91 394 Q88 398 84 395 Q79 397 76 392 Q71 391 71 386 L67 383Z',
    R(85,383,16,'fffcf3','fff0dc','ffd1b6','d88174'),'764055',1.5);
  P(hand,'M73 378 Q79 380 82 388 L85 391 Q81 392 77 387 Q78 396 73 390 Q70 389 72 383Z',
    V(379,393,'fff2e4','fff8ec','ffc097'));
  L(hand,'M73 390 Q77 394 77 387 L81 391 M84 395 L82 392 M91 394 L89.5 391','cd7862',1.05);
  P(q,'M36 342 Q48 328 58 329 Q67 341 86 351 C100 355 80 384 68 383 Q62 380 56 376 Q48 372 36 342Z',
    G(66,335,50,369,'b1a2d5','fffdfc','fbfaff','d2c6ef'),line,1.58);
  P(q,'M48 337 Q63 357 77 353 Q68 355 62 354 Q75 361 67 373 Q61 365 60 350Z M77 348 Q76 357 82 361 L89 354Z',
    V(339,373,'c2b7e899','d6c9ec5e','bcaee884'));
  P(q,'M34 342 Q38 329 56 326 L59 333 Q43 335 37 346Z',pearl(327,346),veil,1.2);
  const edge=node(q,null,69,379,{r:-.79});
  trim(edge,0,-3,6,5.4,7.7);
  P(q,'M83 357 Q83 351 90 354 Q94 356 92 362 L88 359Z',pearl(353,362),veil,.97);
  L(q,'M64 375 Q79 371 86 355','bdb0eb',1.31);
  L(q,'M52 345 Q63 367 71 365 M58 341 Q65 350 75 351','ffffff',1.33);
  bead(q,55,331,3.6);
}
P(torso,'M203 290 L228 290 L232 319 L199 319Z',
  V(294,316,'af626a','e2a295','fff2e6'),'704052',1.32);
P(torso,'M185 319 Q193 312 199 310 L202 301 Q214 304 228 301 L232 310 Q248 314 252 339 L251 363 Q232 387 182 363 L181 340Z',
  H(180,251,'c8b9e6','f9f6ff','ffffff','fafaff','d0c3ec'),line,1.52);
P(torso,'M183 339 Q189 310 200 312 L215 328 L233 311 Q249 320 250 338 Q241 326 233 330 Q220 336 215 332 Q201 326 183 339Z',
  V(307,339,'8c7fbf','c7bde8','f5f4ff'));
P(torso,'M202 300 Q216 305 228 300 L230 308 L216 318 L200 309Z',
  V(301,315,'665294','b1a1db','dbd5ff'),line,1.3);
for(const side of [-1,1]){
  const q=node(torso,null,216,0,{sx:side});
  P(q,'M0 317 Q6 311 15 310 L22 322 Q8 324 0 317Z',moon(310,323),line,1.04);
  L(q,'M0 318 Q15 323 26 330 M7 319 Q18 330 18 335','aa9dd3',1);
  for(let i=1;i<=4;i++)bead(q,4+i*4,317+i*2.1,1.68);
  P(q,'M26 333 Q26 350 10 362 Q18 354 20 350 L9 350 Q23 344 26 333Z','c8bde744');
}
snowJewel(torso,216,316,9.8);
for(let i=0;i<3;i++)crystal(torso,216,331+i*7,2.08);
L(torso,'M185 362 Q213 374 253 367 M185 365 Q226 383 250 371','9685bf',1.3);
const jewellery=group(torso,'Chain',246,366);
for(const [x,y,h] of [[232,374,18],[242,377,13],[251,379,32],[259,373,20]]){
  L(jewellery,'M'+x+' '+y+' L'+(x+1)+' '+(y+h),'8475b6',1.27);
  for(let k=0;k<h;k+=6)bead(jewellery,x+k/h,y+k,1.8);
  crystal(jewellery,x+1,y+h,4.55);
}
L(torso,'M180 373 Q172 384 164 403 M175 372 L160 399','9880bb',1.6);
for(let i=0;i<5;i++)bead(torso,176-i*3,379+4.95*i,2.12);
snowJewel(torso,183,365,14);
snowJewel(torso,249,367,17);

// Horns grow from the temples and bend outwards. The tip is translucent,
// with a shadow at the base of each ridge.
for(const side of [-1,1]){
  const q=node(head,null,219,0,{sx:side});
  P(q,'M81 141 Q94 133 91 121 Q89 116 94 112 Q89 105 94 101 C88 94 100 73 121 71 Q126 71 120 78 Q114 86 118 95 Q122 99 119 104 Q123 107 124 114 Q133 118 132 127 Q140 133 138 141 Q136 146 136 151 Q138 156 132 160 Q134 166 120 176 Q97 181 81 157Z',
    G(100,102,122,168,'f4f1ff','fdfaff','ded7f7','c1b3e2','9d8bc6'),ink,1.77);
  P(q,'M117 75 Q96 88 101 110 Q103 130 88 139 L98 162 Q116 150 121 135 Q123 111 113 101 Q111 84 117 75Z',
    G(99,103,120,114,'cdc3ef','faf9ff','fffeff','dad2f0'));
  for(const [x1,y1,x2,y2,bend] of [[94,98,118,95,9],[94,111,122,108,8],[91,123,132,126,9],[88,133,137,143,5],[85,140,129,161,1],[91,151,113,175,-4]]){
    const middle=(x1+x2)/2, top=(y1+y2)/2-bend;
    P(q,'M'+x1+' '+y1+' Q'+middle+' '+top+' '+x2+' '+y2+
      ' Q'+middle+' '+(top+6)+' '+x1+' '+y1+'Z',V(top,y2+3,'9785caa6','c3b7eb6c'));
  }
  L(q,'M97 92 Q102 81 114 76 M107 112 Q112 114 114 119 M103 122 Q110 125 114 130 M100 137 L106 144','ffffffba',2.2);
}
P(head,'M103 233 C105 158 151 99 203 92 C271 87 318 150 329 222 L311 263 Q294 288 212 292 Q127 288 103 233Z',
  R(221,111,183,'fffcff','edeafa','ddd6f5','968ac2'),ink,1.9);
for(const side of [-1,1]){
  const q=node(head,null,216,0,{sx:side});
  P(q,'M89 242 Q112 232 134 240 Q113 262 87 265Z',
    V(238,264,'ffefd8','fff6e7','e99f95'),'785665',1.7);
  P(q,'M94 251 Q113 238 127 242 Q116 242 111 251 L106 245Z','de8a82');
}
// The bottom of the fringe casts a warm shadow on the forehead and cheeks.
P(head,'M119 214 C128 144 283 133 304 205 Q301 266 279 284 C259 305 167 305 149 286 Q133 276 119 214Z',
  R(215,242,93,'fffcf8',[.57,'fff7f0'],[.8,'fff1e7'],[.94,'ffcfb6'],'df9386'),'604353',1.74);
P(head,'M129 194 Q130 236 140 252 Q153 242 158 231 L157 216 L171 194 Q184 244 215 249 L229 249 L226 237 Q243 222 247 197 Q267 220 279 248 Q294 234 299 204 L251 139Z',
  V(178,248,'d9776966','dd8b7688','ef967f4f','ffbeac28'));
P(head,'M280 211 Q290 258 263 276 Q274 279 281 273 L293 239Z',
  V(211,273,'e7806800','ef978773'));
for(const x of [153,276]){
  glow(head,x,270,20,'ff99705e');
  glow(head,x+2,267,14,'ff7f7536');
  E(head,x+2,268,2.6,1.23,'fffefaac');
}
P(head,'M211 267 Q214 265 216 267Z','f0a18c73');
const lips=group(head,'Lips');
P(group(lips,'Smile'),'M210.8 283.2 Q213.6 281.1 217.4 283 Q214 283.3 210.8 283.2Z','bc6b5b');
const say=group(lips,'Speak',214,283,{a:0});
P(say,'M208 282 Q212 279 220 282 Q221 290 214 291 Q208 290 208 282Z',
  V(281,291,'772b42','be4c62','e98879'),'99435a',1.1);
P(say,'M209 287 Q214 284 219 287 Q214 294 209 287Z','ffb5a2');
const happy=group(head,'Laugh',0,0,{a:0});
P(happy,'M206 280 Q214 283 222 280 Q222 292 214 293 Q207 293 206 280Z',
  V(281,293,'782639','b84859','ea8383'),'923e57',1.2);
P(happy,'M209 288 Q214 285 220 288 Q214 296 209 288Z','ffa79c');
P(happy,'M207 280 Q210 281 212 281 L210 284Z','fffff5');

// Eyelids and lashes close together. The iris is clipped, so its vertical
// highlights do not squash while the lid passes over them.
const calm=group(head,'Calm');
const awake=group(group(calm,'Startle',215,256),'Awake',215,256);
const blink=group(awake,'Lids',214,258);
const eyes=group(awake,'Eyes');
const shut=group(awake,'Shut',0,0,{a:0});
const sleepy=group(calm,'Drowsy',0,0,{a:0});
const delight=group(head,'Delight',0,0,{a:0});
for(const side of [-1,1]){
  const x=215+side*43, y=249-side*1.18;
  const q=node(blink,null,x,y,{sx:side});
  const aperture=node(q,'Eye mask '+side);
  P(aperture,'M-17 -11 C-13 -22 12 -23 24 -11 Q22 13 6 19 Q-17 24 -17 -11Z',
    V(-20,20,'746584','f4eef5','fffefe','fff8f7'));
  const iris=group(eyes,'Iris'+side,x,y);
  clip(iris,aperture);
  const eye=node(iris,null,x-.36*side,y,{r:.033*side});
  P(eye,'M-14 -16 Q-3 -24 12 -16 Q19 -5 14 10 Q10 20 0 20 Q-11 20 -14 10 Q-18 -3 -14 -16Z',
    V(-18,20,'281946',[.27,'493377'],[.52,'7255bf'],[.73,'9773e6'],'ded3ff'),
    V(-18,20,'24123e','4f3678','ad92d5'),1.22);
  P(eye,'M-15 -1 Q-6 -7 1 0 Q10 -3 15 -6 L14 6 Q11 17 6 18 Q-10 22 -14 7Z',
    V(-3,20,'6e52b2','916edf','b29af6','dedcff'));
  P(eye,'M-9 15 Q-6 8 1 9 Q9 8 11 14 Q8 21 -2 19 Q-7 18 -9 15Z',
    V(9,20,'a88cee','d6c9ff','eeeaff'));
  E(eye,-.5,-2.5,3.7,10.1,V(-13,8,'271645','2e1c5d','64429a','8864c4'));
  P(eye,'M-14 -11 Q-6 -17 6 -14 L12 -10 L8 -6 Q-2 -11 -13 -5Z','e0c7ff25');
  E(eye,-5.5,-7.15,2.8,3.55,'fffefe');
  D(eye,-1,-3.4,1.43,'e8edff');
  D(eye,10.4,6,1.97,'e8e6ff');
  D(eye,-10,9,1.28,'f4eaff');
  star(eye,5.5,11,2.52,'fff3ff');
  D(group(eye,'Glint'+side),-5.5,-7,4.3,'ffffff3d');
  P(q,'M-23 -11 Q-17 -22 1 -22 Q15 -23 24 -26 L21 -22 Q27 -16 35 -17 Q25 -10 22 6 Q22 -5 15 -10 C10 -14 -7 -16 -17 -10 L-19 -5 L-19 -11Z',
    H(-22,36,'664053','2b1725','180e26','231427','562233'));
  P(q,'M9 -21 Q16 -22 19 -26 L18 -22 Q22 -21 25 -23Z M21 -21 Q25 -19 31 -20 L28 -17Z','341724');
  P(q,'M-19 -17 Q-15 -25 3 -26 Q-12 -24 -19 -17Z M7 19 Q15 16 18 10 Q17 16 7 19Z','c2827b');
  P(q,'M-18 -13 Q-10 -21 2 -19 Q-12 -17 -18 -13Z','cf919258');
  for(const p of [shut,sleepy]){
    P(node(p,null,x,y,{sx:side}),'M-18 6 Q-2 15 19 5 L24 1 L22 6 L27 4 Q13 15 -5 13 Q-14 11 -18 6Z','3b1c34');
  }
  P(node(delight,null,x,y,{sx:side}),'M-17 6 Q-2 -11 18 -5 L24 -10 L20 -5 L27 -7 L22 0 Q-2 -3 -17 6Z','321632');
  glow(delight,x+side*15,267,16,'ff856a83');
  const blush=node(delight,null,x+side*16,268);
  L(blush,'M-6 1 L-4 -3 M0 1 L2 -3 M6 1 L8 -3','ee9080a1',1.32);
}

// The forward locks overlap the collar. Their roots move with the head but
// the tips follow a slightly delayed rhythm.
for(const side of [-1,1]){
  const curl=group(head,'Curl'+side,216+side*105,236);
  const q=node(curl,null,216,0,{sx:side});
  P(q,'M101 212 C146 248 75 300 99 329 Q95 336 78 327 Q79 337 90 337 C72 339 44 324 55 293 Q85 249 84 231Z',
    G(68,263,99,322,'9385bd','d0c6ec','f9f6ff','e6e0fa','a69acc'),line,1.54);
  P(q,'M101 248 Q101 266 82 284 Q59 312 72 327 Q53 315 61 294Z',
    V(248,325,'b5a9dd','f9f8ff','ffffff','faf7ff'));
  P(q,'M101 269 Q82 300 87 318 Q81 309 82 298 Q68 322 84 334 Q69 330 72 310Z',
    V(269,335,'a699d552','cec5ea68','9f93cf63'));
  L(q,'M104 273 Q88 304 98 322 M66 318 Q61 303 70 293','9386bc8c',1.06);
}
const fringe=group(head,'Fringe',212,98);
P(fringe,'M204 85 C258 72 322 115 337 180 C343 207 349 223 368 224 Q363 228 348 224 Q363 240 383 238 Q374 245 358 240 Q366 255 361 269 Q360 233 331 234 Q316 246 316 274 Q312 258 316 246 Q306 273 274 279 Q286 271 286 260 Q275 271 269 269 Q288 249 276 213 L274 226 Q260 213 247 183 Q247 207 230 231 L232 214 Q227 229 221 235 Q222 240 227 245 Q220 244 215 241 L208 244 L210 239 Q183 229 172 187 Q161 210 157 233 L150 211 Q146 229 145 250 Q145 264 158 276 Q144 275 135 264 Q138 276 150 287 C125 284 106 266 104 253 Q100 262 107 276 Q93 272 89 242 Q82 254 88 272 Q74 264 81 231 Q63 237 51 228 C83 233 95 185 104 165 C127 108 170 86 204 85Z',
  V(82,286,'fffbff',[.26,'faf8ff'],[.52,'f6f2fc'],[.78,'e6dffa'],'b3a3dd'),ink,1.82);
P(fringe,'M180 99 C121 119 109 181 96 223 Q87 238 85 257 Q95 245 99 228 Q99 266 131 279 Q108 234 131 178 Q142 131 180 99Z',
  G(91,200,136,210,'d0c6ed','f1edff','ffffff','ece6ff'));
P(fringe,'M206 99 Q153 111 146 184 Q141 217 156 232 Q159 197 172 186 Q180 220 206 237 L201 221 Q211 239 225 241 L213 229 Q220 219 229 210 L230 224 Q246 203 246 156 Q250 182 273 212 Q291 123 220 96Z',
  R(211,154,90,'fffefe','fcfaff','f6f2ff','e5def7'));
P(fringe,'M197 122 Q181 175 226 209 Q176 189 197 122Z M172 186 Q172 225 188 229 L181 220 Q194 235 205 236 Q178 213 172 186Z',
  V(123,238,'d6ceeb47','b4a6da9b','beafe18a'));
P(fringe,'M196 123 Q190 184 226 208 Q199 176 196 123Z M233 115 Q249 139 247 182 Q246 145 238 139Z',
  V(130,203,'e3dbfc00','fffdff','f9f6ff'));
P(fringe,'M251 111 Q306 130 308 215 Q310 251 284 274 Q290 255 297 247 Q277 231 275 202 Q282 159 251 111Z',
  G(273,165,301,242,'fcfbff','f4f1ff','e4dffa','cac1ed'));
P(fringe,'M256 99 Q316 117 334 185 Q332 201 340 216 Q305 205 297 166Z',
  V(103,206,'f2edff','e3ddf8','b7a9e1'));
P(fringe,'M299 137 Q303 169 320 192 Q342 222 371 236 Q349 234 324 212 L315 243 Q299 258 289 270 C311 226 303 162 299 137Z',
  V(153,264,'d4c7f2','b1a3d7','dad1f2','f2f0fc'));
P(fringe,'M168 151 Q158 186 164 193 L157 218 L153 194 Q159 180 168 151Z M217 228 Q225 206 236 203 Q222 229 223 234Z M142 231 Q128 258 146 281 Q119 264 131 202 Q130 233 138 245Z',
  'fff6ff91');
L(fringe,'M90 242 Q93 180 134 139 M102 219 Q103 256 120 265 M146 249 Q122 213 142 165 Q167 108 199 108 M149 216 Q147 196 156 177 M172 188 Q168 175 176 148 M200 110 Q172 172 221 207 M199 123 Q192 164 207 182 M246 183 Q249 166 244 144 M277 215 Q273 149 249 119 M271 128 Q301 170 296 232 M286 261 Q305 239 301 209 M349 226 Q335 220 326 204',
  '9687be91',1.22);
P(fringe,'M156 128 C169 110 199 94 209 110 Q186 104 156 128Z M220 110 Q236 90 265 126 Q238 105 220 110Z',
  V(101,126,'aa9ad8','c4b8eb','d4caed'));
P(fringe,'M139 165 Q157 138 184 146 Q170 149 171 157 L163 154 L157 163 L150 159Z M203 143 Q217 151 232 144 L238 158 Q222 162 209 159Z M253 136 Q272 142 278 149 L283 160 L271 155 L262 159Z',
  V(138,167,'ffffff4d','ffffffd5','ffffff36'));
for(const [x,y,r,a] of [[125,168,2.2,.44],[132,161,3,.46],[182,152,2.5,.05],[191,148,1.8,.2],[216,155,3.2,-.08],[235,147,2.8,-.2],[246,144,2.3,-.4],[285,153,3.5,-.33]]){
  E(node(fringe,null,x,y,{r:a}),0,0,r,r*2.33,'ffffffbd');
}
P(head,'M140 209 Q162 192 185 206 Q165 197 140 209Z M236 205 Q254 191 278 207 Q256 198 236 205Z','9784b99e');
P(blink,'M133 237 Q142 237 151 230 L156 231 Q141 237 147 253 Q142 249 133 237Z M273 229 Q282 234 295 233 Q288 238 283 250 Q287 236 273 229Z',
  H(133,295,'562335','210d22','582432'));
const sprout=group(head,'Sprout',209,88);
P(sprout,'M211 94 C179 63 208 36 233 38 Q248 38 252 49 C222 34 205 65 211 94Z',
  G(203,57,224,76,'fffefd','fffaff','ded8f5','b5a7db'),ink,1.73);
P(sprout,'M204 71 Q209 41 240 42 Q212 47 204 81Z','ccc2ead9');
L(sprout,'M211 51 Q219 43 229 42','ffffff',2);

// Hair ornament, independent tassel and polished metal highlights.
const charm=group(head,'Tassel',321,208);
P(charm,'M314 205 Q302 234 316 236 L322 221 L333 235 L332 208Z',
  moon(210,236),line,1.35);
L(charm,'M322 207 L325 253 M316 208 Q310 220 313 234','544078',1.9);
for(const [x,y,r] of [[314,218,3],[323,221,4.2],[315,228,2.4],[324,231,3.2],[325,239,3.2]]){
  bead(charm,x,y,r);
}
P(charm,'M321 245 L328 245 Q330 266 334 283 Q327 287 318 285 Q316 271 321 245Z',
  H(317,334,'a997da','fffcff','e9e6ff','978bcb','d8ceff'),line,1.42);
L(charm,'M325 252 L326 281 M328 252 L331 280','b1a4dc',1.12);
L(charm,'M322 264 L321 282','ffffff',1.27);
crystal(charm,325,246,6);
glow(head,321,196,32,'5e4eaa77');
snowJewel(head,321,193,27.8);
star(group(head,'Flash'),317.4,187,6.1,'fffaff');
star(head,339,185,3.4,'ffffff');

// Wind and weather stay fixed to the stage as the character jumps.
const sparks=group(art,'Sparks',0,0,{a:0});
const flecks=[[77,166],[443,149],[487,218],[82,284],[450,375],[127,56],[383,68]];
for(const [i,[x,y]] of flecks.entries()){
  const q=group(sparks,'Twinkle'+i,x,y);
  star(q,x,y,14,'ffffff');
  star(q,x,y,11,V(-1,1,'ffffff','99dfff','b481ff'));
  star(q,x,y,6,'ffffff');
}
const sky=weatherArt({art,head,group,gold,cheeks:[[153,270,22],[276,267,21]],
  places:[[102,56],[67,191],[204,4],[92,315],[428,37],[481,139],[472,283],[410,366]]});

const idle=timeline('Cloud drift',360);
idle.add(j.Breath,{y:wave(366,1.94)})
  (j.Head,{r:wave(0,.023,360),y:wave(297,1.38,180,10)})
  (j.Sprout,{r:wave(0,.092,120,18),sx:wave(1,.064,180,27)})
  (j['Back hair'],{r:wave(0,.023,180,26)})
  (j.Fringe,{r:wave(0,.009,180,20)})
  (j.Train,{r:wave(0,.021,180,21)})
  (j.Skirt,{r:wave(0,.016,180,14)})
  (j.Chain,{r:wave(0,.078,120,39)})
  (j.Tassel,{r:wave(-.014,.077,180,33)})
  (j.Tail,{r:wave(0,.101,180,7)})
  (j.Flash,{a:ease([0,.21],[18,1],[36,.16],[175,0],[186,1],[201,.08],[360,.21])});
const open=ease([0,1],[74,1],[79,.04],[82,.04],[89,1],[206,1],[211,.04],[215,.04],[221,1],[242,1],[246,.04],[250,.04],[257,1],[360,1]);
const visible=open.map(([f,t])=>[f,t<.22?0:1]);
idle.add(j.Lids,{sy:open,a:visible})(j.Eyes,{a:visible})(j.Shut,{a:visible.map(([f,n])=>[f,1-n])});
for(const s of [-1,1]){
  const x=215+s*43, y=249-s*1.18;
  idle.add(j['Wing'+s],{r:wave(0,.085*s,120,20),sy:wave(1,.061,120,24)})
    (j['Flounce'+s],{r:wave(0,.034*s,180,43)})
    (j['Lock'+s],{r:wave(0,.036*s,180,39)})
    (j['Curl'+s],{r:wave(0,.062*s,180,31)})
    (j['Glint'+s],{a:wave(.55,.44,120,30)})
    (j['Iris'+s],{
      x:ease([0,x],[51,x],[61,x+1.4],[75,x+1.4],[83,x],[156,x],[167,x-1.5],[212,x-1.5],[222,x],[360,x]),
      y:wave(y,.87,180),
    });
}

const {hold,speech}=speechTracks(j);
const {rest,poke,move}=reaction(j,'Take flight',98);
move('Bounce','y',[0,0],[6,3],[18,-21],[26,-19],[34,-25],[46,-11],[55,3],[63,-3],[75,0]);
move('Flick','r',[0,0],[8,-.068],[28,.34],[44,.21],[58,-.055],[78,.06],[96,0]);
move('Skirt','sx',[0,1],[8,1.025],[23,.96],[45,1.088],[61,1.04],[81,1]);
move('Train','sy',[0,1],[5,.98],[18,1.049],[36,1.032],[52,.94],[63,1.04],[82,1]);
for(const s of [-1,1]){
  move('Flap'+s,'r',[0,0],[6,.12*s],[15,-.65*s],[24,.28*s],[32,-.49*s],[45,.21*s],[57,-.23*s],[75,.075*s],[94,0]);
  move('Arm'+s,'r',[0,0],[7,.038*s],[20,-.73*s],[37,-.59*s],[53,-.29*s],[61,.063*s],[79,0]);
  move('Wrist'+s,'r',[0,0],[12,.08],[22,-.22],[33,.07],[46,-.21],[69,.034],[94,0]);
  move('Step'+s,'r',[0,0],[9,-.04*s],[34,-.24*s],[55,0],[62,.02*s],[72,0]);
}
for(const n of ['Lips','Calm']) move(n,'a',[0,1],[6,1],[9,0],[57,0],[61,1]);
for(const n of ['Laugh','Delight']) move(n,'a',[0,0],[6,0],[9,1],[57,1],[61,0]);
move('Sparks','a',[0,0],[8,0],[16,1],[51,1],[83,0]);
for(const [i,[x,y]] of flecks.entries()){
  const f=5+i*2;
  const scale=ease([0,.03],[f,.03],[f+15,1.15],[f+23,.81],[f+34,1],[85,.03]);
  poke.add(j['Twinkle'+i],{x:ease([0,x+(270-x)*.27],[65,x]),y:ease([0,y+78],[49,y],[87,y-15]),sx:scale,sy:scale});
}
weatherMachine({j,idle,hold,speech,rest,poke,...sky});
save(new URL('./puff.riv',import.meta.url));
