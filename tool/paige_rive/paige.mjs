// Claude 娘 · 小笺. Vector adaptation of the supplied 1106 × 556 turnaround.
// Coordinates refer to the front view. See NOTICE.txt for sources and credits.
import {
  board, node, clip, path as P, ellipse as E, dot as D, line as L,
  grad as G, radial as R, timeline, save,
} from '../nori_rive/vector.mjs';
import {
  joints, star, ease, wave, weatherArt, speechTracks, reaction, weatherMachine,
} from '../nori_rive/weather.mjs';

const art=board('Paige',540,540);
node(art,'Claude 娘 · ZipZipPipe · Q 版参考 @BKSLXM · Flutter Weather · See NOTICE.txt');
const V = (y,v,...stops) => G(0,y,0,v,...stops);
const H = (x,u,...stops) => G(x,0,u,0,...stops);
const ink='47252b', hair='80301f', brass='854522', lace='9e6b57';
const gold=(y,v)=>V(y,v,'fff3b0','db873a','a95424','ffd775');
const umber=(y,v)=>V(y,v,'513633','231a1e','3e3031','201820');
const ivory=(y,v)=>V(y,v,'e4bba4','fff8e7','fffef7','f5dfc8');
const coral=(y,v)=>V(y,v,'9c3620','d95321','ff8235','ff9752','d44822');
const glow=(q,x,y,r,c)=>D(q,x,y,r,R(x,y,r,c,c.slice(0,6)+'00'));
const {j,group}=joints();
function stud(q,x,y,r=3){
  D(q,x,y,r,R(x-r*.26,y-r*.51,r*1.44,'fffbc1','f2a546','c0692c','8d3b1c'),brass,.8);
  D(q,x-r*.29,y-r*.4,r*.27,'fffef5');
}
// Eight long points and eight tiny stitches make up the embroidered flowers.
function rosette(q,x,y,r,col){
  const s=node(q,null,x,y,{sx:r,sy:r*1.08});
  for(let i=0;i<8;i++){
    const n=node(s,null,0,0,{r:i*Math.PI/4});
    P(n,'M0 -.99 L.13 -.35 L0 -.1 L-.13 -.35Z',col);
    D(n,.23,-.53,.059,col);
  }
  D(s,0,0,.23,col);
}
const stage=node(art,'Framing',52,-31,{sx:1.08,sy:1.08});
const root=group(stage,'Bounce');
const body=group(root,'Breath',202,349);
const nod=group(body,'Nod');
const head=group(group(nod,'Lift'),'Head',200,281);

// The fine outer loops are separate from the weight of the long hair.
const back=group(head,'Hair',193,185);
const loose=group(back,'Loose',200,192);
P(loose,'M138 90 C80 130 24 224 81 242 L85 238 C28 221 94 138 142 101Z M97 228 Q43 315 72 324 Q95 321 96 282 C87 304 76 316 71 315 Q56 309 101 242Z',
  coral(145,325),hair,1.5);
P(loose,'M107 271 C78 323 6 329 45 369 L48 363 C15 333 89 317 113 280Z M69 346 C40 380 20 417 55 422 Q76 423 86 394 L82 390 Q40 445 45 389 Q51 373 81 350Z',
  V(267,424,'b8391f','ff8339','f77330','ca4a20'),hair,1.6);
P(loose,'M297 218 C301 274 363 298 360 327 Q359 346 337 353 L342 358 C402 324 345 299 329 275 Q309 252 306 220Z M284 239 C300 328 428 342 358 389 L362 393 C440 346 307 320 295 231Z',
  coral(234,379),hair,1.5);
P(loose,'M331 360 C380 366 393 427 318 426 L318 418 Q373 421 369 392 Q366 372 328 367Z M332 389 C388 449 306 495 273 386 L282 377 C302 482 373 452 327 395Z',
  V(357,456,'bf381f','ff8d3e','fc7d35','d44920'),hair,1.6);
P(back,'M96 206 C97 113 126 76 186 79 C260 60 309 137 304 219 Q294 277 333 321 C383 357 360 401 334 407 Q351 433 308 448 L270 420 L126 424 Q91 461 66 414 Q30 394 62 347 Q92 311 91 272Z',
  V(190,448,'742223','8f271e','c03a21','e65324','a3311e'),hair,2);
P(back,'M109 233 Q182 204 277 229 Q264 287 313 349 L271 356 L137 373 Q164 348 132 305 Q117 299 96 328Z',
  R(200,321,105,'411623','762224','bc3820'));
P(back,'M128 258 Q148 286 128 330 Q155 301 159 268Z M254 287 Q264 323 287 332 L267 255Z',
  V(245,321,'8f271d','dd4f21','fa763d'));
const left=group(back,'West',106,225);
P(left,'M99 194 C100 263 109 276 80 312 C52 344 23 386 45 414 Q53 425 64 421 C45 423 37 391 73 376 Q46 398 81 430 Q64 446 55 428 Q63 449 80 438 L88 449 Q88 426 117 413 L111 365 C100 320 153 306 141 245Z',
  G(75,241,113,434,'c64826','f36123','ff9146','ff7730','df4a21'),hair,1.9);
P(left,'M113 252 C121 297 56 324 69 387 Q77 403 102 405 Q83 394 102 365 Q86 397 122 399 Q91 379 144 332 L118 305Z',
  V(252,407,'923224','df461e','ff6e25','f78235','b33420'),'98341d',1.3);
P(left,'M109 262 Q100 312 61 350 Q92 306 86 303 Q109 281 109 262Z M63 349 Q36 382 45 409 Q43 382 80 342 Q62 360 60 368Z M85 326 Q107 306 116 296 C101 318 78 333 74 361Z',
  V(263,408,'ffb96e66','ffd18a95','ffc7842b'));
P(left,'M54 402 Q53 424 78 416 Q94 435 80 440 Q81 433 70 428 Q53 418 54 402Z M65 369 Q52 418 101 420 Q66 396 65 369Z',
  V(369,440,'b4351c','f16128','f97c33'));
L(left,'M99 291 Q77 329 56 350 M53 417 Q38 399 69 369 M85 406 Q94 423 91 433 M77 337 Q94 317 106 306 M119 304 Q138 297 132 275','9f311fa3',1.4);

const right=group(back,'East',279,226);
P(right,'M267 189 C270 243 249 289 282 359 Q323 402 291 429 Q301 427 311 420 Q323 454 346 430 Q364 415 351 397 C366 386 374 351 334 321 Q309 299 296 230Z',
  G(262,254,351,401,'a73420','d94c23','fb7331','ff9849','f36627'),hair,1.9);
P(right,'M292 242 Q295 301 338 340 C380 383 350 410 308 401 C342 388 309 360 304 350 Q282 329 292 242Z',
  G(279,293,343,397,'b83a23','f36225','ff8535','ff9d4b','ef5b24'),'aa351e',1.4);
P(right,'M297 268 Q313 309 324 316 C362 359 407 405 357 416 Q381 410 345 370 Q314 342 297 268Z',
  V(264,416,'8b251f','ec5a24','ff9637','fc8431'),hair,1.6);
P(right,'M275 279 Q272 332 304 366 Q272 351 275 279Z M310 319 Q327 351 338 356 Q352 383 321 398 Q330 380 305 343Z M314 435 Q340 436 327 412 Q366 403 350 375 Q364 413 335 416 Q339 440 314 435Z',
  V(278,429,'75242177','a53221b4','e3522489','9b2c205c'));
P(right,'M297 287 Q309 315 331 343 Q311 330 297 287Z M337 344 Q381 375 378 398 Q372 375 354 364Z M345 359 Q363 396 320 400 Q352 389 345 359Z',
 'ffd3897c');
L(right,'M283 277 Q291 336 313 345 M294 295 Q306 339 332 368 M312 430 Q326 422 323 405 M350 386 Q340 399 329 400','a43821b0',1.32);

// Cream shoes peek out below the underskirt.
for (const side of [-1,1]){
  const x=202+side*27;
  const leg=group(root,'Step'+side,x,455);
  const q=node(leg,null,x,0,{sx:side});
  P(q,'M-13 456 L12 456 L10 485 L-10 485Z',ivory(466,485),ink,1.6);
  P(q,'M-13 475 Q1 474 12 477 Q19 493 13 499 Q3 503 -11 500 Q-18 498 -13 475Z',
    V(476,501,'c5937a','fff2d9','fffefa','efdecd','7b423a'),ink,1.65);
  P(q,'M-11 482 Q-8 485 -12 494 Q-12 499 8 498 Q-7 501 -14 496Z','b57d6b6b');
  L(q,'M-12 495 Q0 500 14 495 M-9 484 Q3 487 11 483','d5ab896f',1.3);
  rosette(q,0,482,7.3,'c87d35');
  E(q,6,491,3.5,1.8,'ffffff');
}

// The petticoat, embroidered panels and hanging sash all pivot at the belt.
const skirt=group(body,'Skirt',201,346);
const hem=group(skirt,'Hem',201,356);
P(hem,'M94 430 Q201 382 304 433 L314 450 C291 483 108 483 84 451Z',
  V(428,475,'b47152','d19670','9d6053','f7d9bc'),ink,1.65);
for(let i=-9;i<=9;i++){
  const q=node(hem,null,201+i*11.69,454-i*i*.26,{r:-i*.045});
  P(q,'M-4 -10 L5 -9 Q7 3 8 15 Q5 21 -7 18Z',
    H(-6,8,'c48a6b','ffe8d1','fff9eb','fffdf5','dbac90'),'905c4e',.87);
  L(q,'M-5 14 Q0 16 6 14','eeb884',.94);
  P(q,'M-4 -7 L5 -6 L7 4 Q3 1 -5 5Z','a463494f');
}
P(skirt,'M170 342 L229 342 Q257 394 304 438 Q270 460 195 458 Q123 456 98 439 Q136 394 170 342Z',
  V(345,457,'59342e','f6dbc1','fffcf3','f6e7d0'),ink,2.15);
for(const side of [-1,1]){
  const q=node(skirt,null,201,0,{sx:side});
  P(q,'M24 347 Q71 382 108 430 L99 441 L68 411 L55 420 L9 367Z',
    G(55,364,93,429,'b3816c','ffe9c9','fffdf3','c18565'),ink,1.35);
  P(q,'M16 346 L34 350 Q69 381 100 440 Q73 451 35 455Z',
    H(33,100,'482722','231b20','423435','2b2227','422f2e'),ink,1.8);
  P(q,'M27 356 Q50 380 78 428 Q63 392 39 369Z M65 399 Q87 419 96 438 L85 431Z','97604666');
  L(q,'M29 358 Q55 381 92 435 Q76 443 50 446','bb7440',1.25);
  L(q,'M54 449 L79 443 L97 437','e5a45b',1.42);
  rosette(q,74,422,11.1,'c98b43');
  stud(q,74,422,1.7);
  P(q,'M8 351 L25 349 L59 451 L28 458Z',
    G(10,412,47,403,'9c301c','f15a24','ff8f3f','d34a20'),brass,1.45);
  P(q,'M15 367 Q32 394 36 436 L32 418Z','ffd58769');
  L(q,'M30 453 L54 448 M12 366 L30 449 L52 445','ffd183',1.4);
  rosette(q,40,440,6,'ffcd75');
}
P(skirt,'M178 346 L208 344 L226 458 Q184 462 144 453Z',
  H(144,226,'dfa881','fff9ec','fffcf5','f8e7d0','fffae9','e0a478'),lace,1.2);
P(skirt,'M182 355 Q171 390 159 449 Q172 409 179 390 L171 436 Q185 396 182 355Z M191 364 L202 430 L198 364Z M210 371 Q207 408 219 452Z',
  V(352,447,'9e62566e','c391791c','b98a6724'));
L(skirt,'M150 449 Q186 455 224 452 M151 446 Q186 452 224 449','d59447',1.24);
rosette(skirt,194,433,12,'dfa251');
for (const x of [162,170,179,208,216]) {
  star(skirt,x,442,4.5,'e9b573');
  D(skirt,x-3,447,1.2,'db9241');
}
for (const x of [155,178,217]){
  L(skirt,'M'+x+' 425 Q'+(x-4)+' 438 '+(x+4)+' 443','dc9b58',.91);
}
for(const side of [-1,1]){
  const q=node(skirt,null,201,0,{sx:side});
  P(q,'M32 349 Q52 378 92 407 L60 410 Q44 402 38 392 L39 402 L28 394 L16 369Z',
    G(55,377,43,407,'c8936f','fff9e7','fff7df','b47a5e'),'7d4631',1.25);
  L(q,'M42 372 Q58 395 80 404 L62 405','e4ad64',1);
}

// Sleeves are loose at the elbows. Hands rotate inside the ruffled cuffs.
for(const side of [-1,1]){
  const arm=group(body,'Arm'+side,201+side*32,302);
  const q=node(arm,null,201,0,{sx:side});
  const palm=group(q,'Wrist'+side,90,356);
  P(palm,'M80 350 C90 346 94 349 100 348 Q111 346 115 351 Q118 354 111 355 L118 357 Q123 361 117 362 Q122 368 114 367 Q117 372 110 370 Q110 376 104 372 Q97 370 92 365 L81 363Z',
    R(104,357,18,'fffdf5','fff3e1','ffcfab','e3866a'),'883f30',1.48);
  P(palm,'M92 352 Q106 352 113 349 Q116 353 108 355 Q103 357 100 359 Q100 355 92 352Z',
    V(348,358,'fff9e3','ffefd9','fca987'));
  L(palm,'M101 358 Q104 355 112 354 M117 362 L109 359 M114 367 L106 363 M110 370 L104 366',
    'ce7658',1.06);
  P(q,'M21 300 Q41 287 51 310 L59 312 Q66 326 85 328 Q96 329 92 348 Q85 380 61 364 L51 355 L30 337Z',
    G(62,318,47,357,'e2aa87','fff2da','fffdf6','fae6d2','c48d72'),lace,1.65);
  P(q,'M33 310 Q45 341 59 343 L49 330 Q64 337 77 328 Q64 341 79 340 Q62 347 79 355 Q63 356 62 365 Q34 348 33 310Z',
    G(53,313,47,359,'ab73654a','d6a08050','d2916a80'));
  L(q,'M53 313 Q49 323 58 328 M42 320 Q47 333 54 336 M57 354 Q66 355 73 346','cf9f86',1.15);
  P(q,'M77 339 Q91 331 93 342 Q103 342 99 352 Q88 355 93 368 Q86 375 83 369 Q75 372 74 365 Q67 357 77 339Z',
    G(71,350,96,358,'ae6b4f','ffebcc','fffdf5','efd0b7'),lace,1.45);
  P(q,'M94 344 Q81 343 77 367 Q82 359 86 360 Q84 356 94 344Z','c68a6b56');
  L(q,'M88 340 Q78 345 76 362 M95 345 Q86 346 82 365','fffaf0',2);
  L(q,'M76 342 Q70 352 74 364','ce903e',1.4);
}

P(body,'M171 294 Q198 283 227 295 Q244 303 236 312 L238 341 L163 342 L165 312 Q160 302 171 294Z',
  H(163,239,'b87b61','fffbeb','fff4e7','fff9eb','b57768'),ink,1.5);
P(body,'M171 299 Q185 312 178 331 L167 319Z M229 300 L234 321 L224 335 Q217 311 229 300Z','d6986e76');
for(const side of [-1,1]){
  const q=node(body,null,201,0,{sx:side});
  P(q,'M5 301 L25 306 L22 317 Q18 325 23 337 L7 335Z',ivory(296,337),lace,1.04);
  P(q,'M16 302 L25 306 L22 312 L26 317 L21 321 L25 325 L21 332 L26 336 L20 340 L15 321Z',
    V(300,339,'f1caaa','fff5e3','fffdf0','e1ac86'),lace,.8);
  L(q,'M15 311 Q22 314 17 336','b28d79',1.1);
  rosette(q,38,310,6.8,'e5b770');
}
P(body,'M186 284 L216 283 L207 302 L194 302Z',V(283,302,'ad644f','f7b393','ffe6c5'),hair,1.1);
P(body,'M174 292 L182 285 L201 297 L217 285 L227 298 L218 305 L201 300 L184 306Z',ivory(286,307),lace,1.2);
const neck=group(body,'Tie',201,301);
for(const side of [-1,1]){
  const q=node(neck,null,201,0,{sx:side});
  P(q,'M0 301 Q11 305 22 323 L15 322 L15 331 L6 328 L0 306Z',
    umber(301,330),ink,1.4);
  L(q,'M5 307 L13 322','9a6952',1);
}
rosette(neck,201,302,11,'9e5621');
rosette(neck,201,302,9,'ffd775');
stud(neck,201,302,4.35);

P(body,'M161 332 Q196 340 239 332 L244 362 L219 353 L204 350 L160 366Z',
  H(161,243,'20181b','50352c','1c191b','513329','221c20'),ink,1.9);
L(body,'M165 334 Q207 341 237 334 M171 359 L202 348 L224 348 L240 358','ce8642',1.2);
P(body,'M179 337 L212 339 L234 362 L224 364 L202 352 L179 354Z','2016207c');
const sash=group(body,'Sash',219,344);
P(sash,'M226 346 L251 383 L236 388 L226 373 L233 411 L214 391 L208 367Z',
  V(351,407,'462425','271e21','5f3b2e','2a1d1d'),ink,1.4);
P(sash,'M223 346 L239 386 L228 388 L223 375 L229 404 L215 411 L215 382 L201 386 L212 346Z',
  H(202,236,'b5371e','fd7a33','a72d1d','fb7a30','e84c1d'),brass,1.42);
L(sash,'M221 365 L226 401 L217 406 M208 381 L214 377','ffc469',1.2);
for (let i=0;i<12;i++) {
  const t=i/11;
  D(body,178+t*41,341+9*Math.sin(Math.PI*t)+2*t,1.05,'e4a750');
  D(body,219+t*23,344+17*t+2.7*Math.sin(Math.PI*t),1,'e2a24e');
}
stud(body,218,344,6.1);
D(body,218,344,3,'6c241b');
L(sash,'M220 352 L224 380','ffbf52',1.4);
stud(sash,224,382,2.48);
const hang=group(body,'Book',165,338);
const book=node(hang,null,157,343,{r:.39});
P(book,'M-11 0 L10 2 L10 44 L-12 43 Q-15 21 -11 0Z',H(-12,10,'301d1e','8e4825','5d2c1a'),ink,1.8);
P(book,'M9 5 L13 4 L12 43 L9 44Z',gold(12,44),ink,1.16);
L(book,'M-8 4 L7 6 L7 40 L-9 39Z','dc8640',1.05);
rosette(book,0,22,7,'da8b41');
stud(book,0,22,1.7);
L(hang,'M170 334 L164 346 L155 344','ba7433',1.2);

// Slightly tipped head as seen in the front drawing. Each eye has its own
// tangent to the face so the lower lid stays in place while blinking.
P(head,'M101 227 C73 144 127 68 196 69 C255 58 306 115 304 180 Q301 249 274 261 L252 265 L132 270Z',
  R(205,117,150,'fd9955','ef652a','c84a20','8b2f20'),hair,2);
P(head,'M109 207 Q106 132 199 132 Q296 121 276 220 C273 256 259 274 220 283 Q168 292 141 278 Q127 266 124 246Z',
  R(195,230,94,'fffcf7',[.6,'fff9f2'],[.78,'fff4e6'],[.92,'ffdcc4'],'e98a69'),'5e2b27',1.62);
P(head,'M111 222 Q127 225 146 183 Q152 218 185 236 L181 225 Q193 237 209 236 Q201 230 208 218 L216 229 L219 169 Q240 212 278 219 L272 126 L128 122Z',
  V(151,238,'c36441','f9b190','e9977666','f4825c41'));
P(head,'M252 208 Q269 229 240 265 Q248 265 263 258 Q278 242 268 205Z',
  V(208,261,'df6c56a0','e7794933'));
glow(head,148,260,19,'ffa16666');
glow(head,238,249,23,'ff925c77');
glow(head,244,250,15,'ff93664b');
E(head,246,247,3,1.4,'ffffffaf');
P(head,'M190 249 Q192 247 194 249Z','f8ae8c9f');
const lips=group(head,'Lips');
P(group(lips,'Smile'),'M193.8 267.6 Q196 265.1 200 266.9 Q198 266.5 196.4 268Z','a6523e');
const say=group(lips,'Speak',197,267,{a:0});
P(say,'M191 266 Q196 263 202 264 Q203 271 197 274 Q192 274 191 266Z',
  V(264,274,'722231','b54131','ed855a'),'993e29',1.15);
P(say,'M193 270 Q196 267 201 269 Q198 277 193 270Z','ffaf8a');
const exclaim=group(head,'Oh',0,0,{a:0});
P(exclaim,'M190 265 Q196 267 203 263 Q202 274 197 274 Q193 274 190 265Z',
  V(264,274,'6c2730','ec765b'),'a94a38',1.1);
const calm=group(head,'Calm');
const awake=group(group(calm,'Startle',196,242),'Awake',196,242);
const blink=group(awake,'Lids',196,242);
const eyes=group(awake,'Eyes');
const shut=group(awake,'Shut',0,0,{a:0});
const surprised=group(head,'Surprised',0,0,{a:0});
const sleepy=group(calm,'Drowsy',0,0,{a:0});
for(const side of [-1,1]){
  const near=side>0;
  const x=near?235:152, y=near?227:240;
  const frame={sx:side*(near?1:.967),sy:near?1:.93,r:near?-.135:-.158};
  const q=node(blink,null,x,y,frame);
  const white=node(q,'Aperture '+side);
  P(white,'M-21 -6 C-16 -15 8 -19 21 -10 C21 6 16 17 -2 17 Q-21 18 -21 -6Z',
    V(-16,18,'8e6769','ffebe0','fffaf1','fffffa'));
  const iris=group(eyes,'Iris'+side,x,y);
  clip(iris,white);
  const eye=node(iris,null,x-(side>0?1:0),y,{r:near?.018:-.21,sx:near?1:.94});
  P(eye,'M-14 -12 Q1 -20 14 -12 Q17 6 8 15 Q1 19 -9 16 Q-17 5 -14 -12Z',
    V(-14,17,'260f19','641e1b','a03818','f68125','ffe381'),
    V(-12,17,'270e19','6f2214','c7742e'),1.2);
  P(eye,'M-14 0 Q-3 6 3 3 Q9 3 14 -4 Q14 8 7 15 Q-1 19 -9 15 Q-13 11 -14 0Z',
    V(-1,17,'bc3d17','f46e1a','ffc044','ffe17f'));
  E(eye,.25,-2.5,3.25,8,V(-11,6,'260d13','401519','7a2415'));
  P(eye,'M-10 14 Q-7 7 -3 9 Q-1 13 3 9 Q7 7 9 13 Q1 19 -10 14Z','ffec978e');
  D(eye,4.25,-6.7,2.6,'ffffed');
  D(eye,7.8,-3.3,1.13,'ffcf9a');
  E(eye,-8,5.2,1.55,2,'ffce68');
  E(eye,7,10,2,1.3,'fff19ee6');
  P(q,'M-22 -5 Q-16 -17 2 -19 Q19 -19 23 -23 L21 -19 Q26 -16 33 -16 Q29 -11 24 -11 Q20 -1 15 5 Q19 -6 14 -10 Q-3 -16 -17 -8 L-22 -3 L-21 -7 L-26 -5Z',
    H(-26,33,'823727','391314','1c0b15','2c1013','642019'));
  P(q,'M13 -18 Q21 -19 23 -25 Q23 -20 20 -17Z M20 -17 Q29 -15 34 -18 Q31 -15 27 -13Z','301015');
  P(q,'M-21 -13 Q-14 -24 4 -23 Q-13 -22 -21 -13Z M5 17 Q13 16 15 12 Q15 16 5 17Z','bb6d44');
  P(q,'M-10 -15 Q-4 -18 2 -17 L-1 -16Z','d4866185');
  for(const p of [shut,sleepy]){
    P(node(p,null,x,y,frame),'M-21 4 Q-2 14 20 4 L25 1 L22 6 L28 5 C16 12 -5 18 -21 4Z','552126');
  }
  P(node(surprised,null,x,y,frame),'M-20 6 Q-6 -13 18 -4 L23 -8 L20 -3 L26 -5 L20 1 Q2 -5 -20 6Z','4a171b');
  glow(surprised,x+side*6,y+21,15,'ff7d5e55');
}

P(head,'M269 224 Q285 206 293 218 Q303 229 290 245 Q277 258 267 248Z',
  R(284,230,23,'f99163','ffd7b5','fff0dd','ffefdf'),hair,1.53);
P(head,'M276 232 Q285 215 290 224 Q287 221 282 231 Q288 233 283 240 L278 242Z',
  V(220,241,'cb5e43','e88e62','f29870'));
const drop=group(head,'Earring',282,249);
D(drop,282,249,3,'b15122');
L(drop,'M282 250 L285 271','ffe277',1.4);
stud(drop,283,257,2.45);
P(drop,'M284 261 L288 269 L285 277 L281 269Z',gold(263,277),brass,.92);

// Two locks emerge from behind the cheeks and move over the sleeves.
const lcurl=group(head,'Left curl',120,225);
P(lcurl,'M105 201 C106 248 130 255 125 289 Q117 328 149 332 Q135 326 137 307 Q148 337 160 315 Q152 323 144 287 Q133 256 122 222Z',
  G(113,248,148,329,'a33920','c43b20','fe762b','ff8a3c','f16931'),hair,1.34);
P(lcurl,'M128 279 Q127 309 139 326 Q133 311 133 294Z','ffba7466');
const rcurl=group(head,'Right curl',273,237);
P(rcurl,'M263 223 C273 267 246 283 240 321 C236 342 249 357 260 352 Q239 346 263 309 Q285 282 275 242Z',
  H(243,280,'d9521c','ff8740','f9752b','9b251e'),hair,1.5);
P(rcurl,'M264 279 C264 296 245 315 246 336 Q252 309 267 301 Q271 284 264 279Z','ffb45d9f');
L(rcurl,'M257 342 Q247 336 269 305','c347249f',1.42);

// Asymmetrical bangs: the centre lock falls down the bridge of the nose.
const fringe=group(head,'Fringe',187,106);
P(fringe,'M182 72 C226 48 296 105 295 154 Q292 198 279 223 L277 210 Q275 254 248 259 Q259 251 260 212 Q238 203 213 153 Q216 181 207 225 L202 214 L202 205 Q197 221 205 232 Q188 234 175 219 L180 234 Q154 219 147 171 Q144 213 132 233 Q131 249 139 267 Q127 264 117 251 Q122 272 143 278 Q117 287 96 269 Q103 281 117 281 Q89 281 82 246 Q66 277 83 270 Q79 286 65 273 Q53 260 70 224 C96 158 118 64 182 72Z',
  V(67,281,'d65225',[.18,'ee662c'],[.4,'fc8642'],[.63,'fa8947'],[.88,'fa7434'],'c34523'),hair,1.82);
P(fringe,'M98 158 C105 132 150 75 177 84 Q129 97 114 171 Q91 230 114 268 Q86 247 96 186 L78 247 Q74 235 98 158Z',
  G(80,167,112,222,'ee752e','ff984b','ed5627','d74820'));
P(fringe,'M133 249 C102 196 133 105 172 96 Q148 117 149 164 Q144 209 133 228Z',
  G(109,168,150,193,'c84020','ee6d2a','ff9749','ffb868'));
P(fringe,'M147 177 Q137 222 130 232 Q124 218 127 187 Q126 214 133 218 Q146 184 149 136Z','c1491e83');
P(fringe,'M119 138 Q108 174 119 235 Q97 186 119 138Z M96 202 Q89 241 108 266 Q87 250 96 202Z M83 207 Q67 233 66 260 Q69 246 80 235Z','fdc17b78');
P(fringe,'M150 154 C144 128 161 89 179 96 Q212 99 212 153 Q217 179 207 222 L203 199 Q198 223 204 231 Q189 232 174 216 L178 231 Q155 209 150 154Z',
  V(96,231,'dc5723','ff8b40','fb823b','ff9555','ffac6f'));
P(fringe,'M157 178 Q168 219 194 229 L181 219 Q176 210 173 199 L176 214Z M204 169 Q210 185 207 209 Q213 197 210 172Z','f66c2e7c');
P(fringe,'M196 89 C226 75 287 119 283 194 Q277 177 267 173 Q278 211 261 240 C257 195 234 114 196 89Z',
  G(223,90,278,218,'d44a24','f26b30','ff8742','ef632b','c43b21'));
P(fringe,'M207 124 Q253 153 259 210 Q239 197 213 152Z',
  V(121,214,'f5752d','ff8942','ffa050'));
P(fringe,'M211 128 Q212 148 236 177 Q217 161 211 128Z M262 200 L269 191 Q272 240 254 254 Q266 230 262 200Z',
  V(128,250,'bc391f48','a736205c','f2693274'));
L(fringe,'M85 238 Q88 193 116 139 M117 253 Q90 177 149 106 M132 233 Q148 199 148 150 M148 165 Q149 118 174 99 M151 156 Q155 206 177 231 M156 179 Q170 216 190 229 M202 220 Q208 209 211 172 M214 156 Q207 109 185 98 M245 195 Q227 159 217 134 M259 207 Q255 122 204 95 M262 223 Q267 219 268 198 M99 269 Q79 253 90 211',
  'a032218f',1.16);
P(fringe,'M136 200 Q151 192 169 199 Q151 196 136 200Z M204 192 Q221 179 241 184 Q221 182 204 192Z','8c4336d9');
P(fringe,'M97 169 Q120 111 152 94 Q116 117 97 169Z M117 129 Q148 79 185 77 Q150 77 117 129Z M184 74 C214 57 256 84 268 106 Q231 75 207 80Z',
  G(158,87,175,139,'fff4ac91','ffcc7184','ffd98620'));
P(fringe,'M147 104 Q163 83 180 94 Q164 93 147 104Z M187 93 Q205 73 232 116 Q205 87 187 93Z M174 78 Q180 84 182 91 Q185 79 194 76 L180 82Z',
  V(81,110,'ba361f','83221d','d74620'));
P(fringe,'M155 140 Q168 151 187 142 Q192 144 188 164 Q172 157 159 165Z M208 131 Q219 135 230 123 L238 134 Q232 138 219 147Z M121 146 Q135 144 148 132 L143 153 L125 162Z',
  V(127,164,'ffda7f2b','ffd78594','ffe0997f'));
for(const [x,y,r,a] of [[115,152,2.6,.42],[122,147,2.2,.41],[134,153,3,.27],[155,153,2,.04],[190,148,3,.02],[198,145,3.5,-.08],[205,143,2.1,-.2],[225,137,2.5,-.45],[239,123,3.2,-.5],[249,115,1.8,-.5]]) {
  E(node(fringe,null,x,y,{r:a}),0,0,r,r*2.64,'ffe4a379');
}
// Outside corners of the lashes sit just over the fringe.
P(blink,'M119 232 Q124 233 132 227 L132 234 Q132 241 134 245 Q128 235 119 232Z M248 208 Q260 212 272 210 Q263 214 256 222 Q262 211 248 208Z',
  H(119,272,'55221b','210e13','461214'));

// Ribbon tails catch up with the head, then the drop catches up with the tails.
const tails=group(head,'Ribbons',299,151);
P(tails,'M287 139 Q347 155 342 173 L336 188 L351 204 L340 219 L304 196 L286 199Z',
  H(288,344,'291d21','130f18','423235','211b1d','322529'),ink,1.9);
P(tails,'M302 149 L336 168 L326 186 L333 201 L297 177Z',
  G(322,160,308,180,'635047','3a2e2c','1e1820'));
P(tails,'M297 177 L319 178 Q325 209 341 247 L330 252 L334 274 L318 278 L314 268 L299 269Z',
  H(297,336,'b07053','fffdf2','fffaf0','d69973','fffbeb','c88b6d'),lace,1.54);
L(tails,'M305 201 L307 266 M313 209 L319 266 M320 201 L335 237','d1a282',1.25);
P(tails,'M295 154 L312 161 L323 224 L298 228Z M286 152 L310 165 L303 196 L285 195Z',
  H(286,322,'49352f','1a151b','302425','140f16'),ink,1.37);
L(tails,'M289 166 L289 193 L298 194 M310 154 L336 169 L332 175 M305 202 L308 221','735146',1.23);
const pendant=group(tails,'Pendant',305,146);
L(pendant,'M305 146 L317 193','dd8643',1.4);
stud(pendant,311,164,2.6);
stud(pendant,313,171,1.83);
P(pendant,'M315 176 L324 191 L320 202 L311 191Z',gold(176,202),brass,1.2);
P(pendant,'M315 179 L316 191 L321 191Z','fff4b4');
const flower=node(head,'Marigold',289,135,{r:-.18,sx:.89});
D(flower,0,0,30,'652721af');
for(let i=0;i<14;i++){
  const n=node(flower,null,0,0,{r:i*Math.PI/7,sy:i%2?.92:1.08});
  P(n,'M-3 -8 Q-14 -15 0 -35 Q12 -20 4 -8Z',
    H(-8,8,'862c1d','d54a1e','ff9645','e25622','852220'),'823121',1.34);
  P(n,'M0 -31 Q-3 -22 2 -17 Q-5 -17 0 -31Z','ffd7808b');
}
for(let i=0;i<10;i++){
  const n=node(flower,null,0,0,{r:.23+i*Math.PI/5});
  P(n,'M-4 -7 Q-9 -12 0 -23 Q10 -12 3 -7Z',V(-23,-7,'ffa953','de481f','932c1c'),'8c321c',.94);
}
D(flower,0,0,13,gold(-14,14),'632d20',1.65);
stud(flower,0,0,10);
D(flower,1,0,7.8,R(-2,-4,12,'fff8e1','ffae5b','b54224','e45c20'));
star(group(flower,'Flash'),-3,-4,4.7,'fff9d3');
const twinkles=group(art,'Sparks',0,0,{a:0});
const flecks=[[92,154],[424,110],[456,190],[108,230],[417,334],[82,285]];
for (const [i,[x,y]] of flecks.entries()){
  const q=group(twinkles,'Fleck'+i,x,y);
  star(q,x,y,15,'fffef0');
  star(q,x,y,12,gold(-1,1));
}
const sky=weatherArt({art,head,group,gold,cheeks:[[150,259,23],[237,249,23]]});

const idle=timeline('Breeze',360);
idle.add(j.Breath,{y:wave(349,1.45)})
  (j.Head,{r:wave(.003,.029,360,8),y:wave(281,1.14,180,11)})
  (j.Hair,{r:wave(0,.022,180,23)})
  (j.Loose,{r:wave(0,.035,180,43)})
  (j.East,{r:wave(0,.038,180,32)})
  (j.West,{r:wave(0,.041,180,41)})
  (j.Ribbons,{r:wave(0,.056,180,46)})
  (j.Pendant,{r:wave(0,.095,120,23)})
  (j.Earring,{r:wave(0,.105,120,37)})
  (j.Tie,{r:wave(0,.045,180,21)})
  (j.Sash,{r:wave(0,.043,180,22)})
  (j.Book,{r:wave(0,.044,180,15)})
  (j['Left curl'],{r:wave(0,.057,180,38)})
  (j['Right curl'],{r:wave(0,.064,180,44)})
  (j.Fringe,{r:wave(0,.01,180,26)})
  (j.Skirt,{r:wave(0,.022,180,34)})
  (j.Hem,{r:wave(0,.018,180,55)})
  (j.Flash,{a:ease([0,.2],[70,0],[92,1],[118,0],[260,0],[290,1],[310,.2],[360,.2])});
const open=ease([0,1],[79,1],[85,.05],[88,.05],[95,1],[216,1],[222,.05],[225,.05],[233,1],[249,1],[254,.05],[257,.05],[264,1],[360,1]);
const visible=open.map(([f,n])=>[f,n>.24?1:0]);
idle.add(j.Lids,{sy:open,a:visible})(j.Eyes,{a:visible})(j.Shut,{a:visible.map(([f,n])=>[f,1-n])});
for(const side of [-1,1]){
  idle.add(j['Iris'+side],{
    y:wave(side>0?227:240,.85,180),
    x:wave(side>0?235:152,1.3,180,8),
  });
}
const {hold,speech}=speechTracks(j);
const {rest,poke,move}=reaction(j,'Flutter',88);
move('Bounce','y',[0,0],[5,3],[16,-15],[29,3],[38,-3],[50,0]);
for(const side of [-1,1]){
  move('Arm'+side,'r',[0,0],[7,.09*side],[22,-.6*side],[36,-.35*side],[47,-.48*side],[70,.07*side],[84,0]);
  move('Wrist'+side,'r',[0,0],[9,.04*side],[26,-.31*side],[38,.16*side],[50,-.23*side],[72,.065*side],[88,0]);
}
move('Skirt','sy',[0,1],[7,.99],[17,1.04],[29,.94],[41,1.03],[56,.98],[77,1]);
move('Hem','sy',[0,1],[10,.96],[22,1.02],[34,.96],[49,1.024],[71,1]);
move('Skirt','sx',[0,1],[5,1.04],[15,.95],[27,1.074],[43,.98],[63,1]);
for(const side of [-1,1]) move('Step'+side,'r',[0,0],[20,-.17*side],[32,.036*side],[48,0]);
for(const name of ['Lips','Calm']) move(name,'a',[0,1],[5,1],[8,0],[39,0],[43,1]);
for(const name of ['Oh','Surprised']) move(name,'a',[0,0],[5,0],[8,1],[39,1],[43,0]);
move('Sparks','a',[0,0],[4,0],[15,1],[43,1],[67,0]);
for(const [i,[x,y]] of flecks.entries()){
  const f=6+i*2;
  const scale=ease([0,.01],[f,.01],[f+11,1.2],[f+21,.7],[f+31,1],[67,.01]);
  poke.add(j['Fleck'+i],{x:ease([0,x+(270-x)*.19],[47,x]),y:ease([0,y+64],[34,y],[67,y-17]),sx:scale,sy:scale});
}

weatherMachine({j,idle,hold,speech,rest,poke,...sky});
save(new URL('./paige.riv',import.meta.url));
