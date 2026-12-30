// Blue and white maid dress drawn for the left three-quarter view.
// The costume belongs to the character adaptation. See NOTICE.txt.
import {
  node, path as P, ellipse as E, dot as D, line as L, grad as G, radial as R,
} from '../nori_rive/vector.mjs';

const ink = '101331';
const lace = '63638f';
const trim = '9cddff';
const gold = 'ffdd86';
const V = (y,end,...colors) => G(0,y,0,end,...colors);
const H = (x,end,...colors) => G(x,0,end,0,...colors);
const cotton = (top,bottom) => V(top,bottom,'adb0db','edf3ff','fffefe','d6e0fa');
const navy = (top,bottom) => V(top,bottom,'49558e','293361','181b3c');

function gem(parent,x,y,size) {
  const p = node(parent,null,x,y,{sx:size,sy:size});
  E(p,0,0,1,1.15,V(-1,1,'fff8be','edb051','fff2a1'),'643e41',.12);
  E(p,0,0,.7,.87,V(-.8,.8,'162987','287adc','5df0ff'),'544275',.09);
  D(p,-.23,-.36,.23,'ffffff');
  D(p,.28,.4,.12,'ccffff');
}

function bow(parent,x,y,scale,angle,stretch=1) {
  const p = node(parent,null,x,y,{sx:scale*stretch,sy:scale,r:angle});
  for (const side of [-1,1]) {
    const loop=node(p,null,0,0,{sx:side});
    P(loop,'M1 -3 C9 -10 19 -16 24 -12 C28 -9 27 8 23 12 Q19 16 3 5Z',
      G(8,-11,18,13,'bdf4ff','49b4ff','2364dc','172b82','406bcf'),ink,1.5);
    P(loop,'M5 1 Q19 0 23 -7 Q22 0 16 3 Q22 3 23 10 Q13 6 5 5Z',
      G(5,1,21,8,'173285','24439b','111e63'));
    P(loop,'M6 -3 Q17 -12 22 -11 Q25 -10 23 -8 Q15 -8 6 -3Z','c8f6ffbb');
    P(loop,'M7 5 Q21 13 24 8 Q23 15 7 5Z','74ceff');
    L(loop,'M8 1 Q13 3 17 3','5098f9',1);
  }
  P(p,'M-5 -5 Q1 -8 5 -5 Q9 0 5 5 Q0 8 -5 5 Q-8 0 -5 -5Z',
    V(-6,6,'91eaff','2a81f2','163891'),ink,1);
  gem(p,0,0,4.1);
}

// Each stocking and shoe can pivot from underneath the skirt.
// Keep the sheet's round toe and low heel. Cool reflections on black leather
// distinguish the upper from the matte sole as the feet rotate.
function shoe(parent,x,y,scale) {
  const p=node(parent,null,x,y,{sx:scale});
  P(p,'M19 -15 C22 -11 22 2 20 6 Q16 8 11 7 C6 9 -17 10 -23 7 Q-27 4 -24 -4 Q-22 -9 -17 -10 L-13 -13 C-7 -19 3 -16 10 -10 Q15 -11 19 -15Z',
    R(-12,-9,33,'424857',[.28,'222530'],[.57,'0e0f16'],[.82,'191b25'],'090a10'),'080914',1.65);
  P(p,'M-23 -1 Q-21 -9 -16 -9 Q-8 -16 6 -10 C-7 -10 -13 -5 -15 -1 Q-18 1 -23 -1Z',
    G(-20,-8,-10,-2,'a9bad373','7586a447','49507100'));
  P(p,'M12 -8 Q16 -9 19 -12 Q21 -6 20 0 Q16 3 9 3 Q14 -2 12 -8Z',
    H(10,21,'373c4b00','5c64774d','858b9940','24283f00'));
  P(p,'M-24 2 Q-16 7 6 4 Q14 4 20 1 L20 5 Q12 6 9 6 Q-10 9 -23 6Z',
    V(2,8,'06060c','11121b','252630'));
  L(p,'M-23 2 Q-16 7 6 4 Q14 4 20 1','737a9369',.8);
  P(p,'M-21 -4 Q-19 -8 -13 -9 Q-16 -8 -18.5 -4.8 Q-20 -3.3 -21 -4Z','e5f0ffac');
  L(p,'M-12 -12.7 C-7 -17.4 3 -15 10 -9 Q15 -10 18.5 -13.4','858da66c',.85);
}

// The stockings stay tucked behind the hem while the legs move on landing.
function feet(body,joint) {
  const far=joint(body,'Far foot',679,388);
  const near=joint(body,'Near foot',718,388);
  P(far,'M653 371 C648 391 657 404 662 417 C662 428 665 435 666 450 Q668 456 666 466 L668 475 L695 475 L697 464 C694 454 707 434 697 417 Q693 392 692 371Z',
    H(660,702,'aca7c5','eceaf2','f5f3f7','edebf0','b9b3d0'),ink,1.6);
  P(near,'M694 374 C689 392 700 406 705 422 C711 440 713 453 710 467 L713 477 L743 477 L746 466 Q744 457 748 443 Q753 427 744 416 Q733 387 735 370Z',
    G(703,435,750,432,'bdb8d3','ecebf2','f7f5f9','f1eff6','b8b2cd'),ink,1.6);
  P(far,'M663 418 Q681 430 694 415 Q685 435 689 460 Q673 448 664 439Z',
    V(417,451,'9187b038','fffef933','eae5f400'));
  P(near,'M704 414 Q718 399 731 404 C714 408 713 420 709 426Z',
    V(405,426,'9590b45f','8473a200'));
  for (const [p,x] of [[far,678],[near,724]]) {
    const sock=node(p,null,x,0);
    P(sock,'M-16 397 L15 392 L14 420 Q6 426 -14 418Z',
      V(397,423,'48456bde','75749c7a','9281af00'));
  }
  shoe(far,678,480,1);
  shoe(near,724,482,1.08);
}

function sash(body,joint) {
  const p=joint(body,'Sash',731,311);
  P(p,'M737 314 C764 341 795 317 807 354 L795 352 L791 364 C776 343 754 360 733 321Z',
    G(755,316,782,361,'131f63','2574d0','87dcff','386fc6'),ink,1.7);
  P(p,'M740 319 Q758 311 783 333 Q796 336 800 344 Q760 333 740 319Z','c3f4ff92');
  P(p,'M742 313 C762 310 786 306 781 286 Q776 273 758 283 Q739 293 737 306Z',
    G(748,287,774,311,'93edff','3e9ff2','1c459f','4688ff'),ink,1.8);
  P(p,'M745 308 Q756 303 770 289 Q785 289 766 302 Q763 307 745 308Z','19367e');
  P(p,'M747 297 Q772 275 778 289 Q773 283 747 297Z','c8fbff');
  P(p,'M739 307 Q754 305 772 310 C788 314 781 327 771 332 Q749 328 739 315Z',
    V(308,332,'a9eeff','4aacf9','2255b1'),ink,1.4);
  P(p,'M743 312 Q765 314 776 322 Q761 322 743 312Z','224b99');
  L(p,'M770 318 Q778 320 778 324','93edff',1.4);
}


// A gathered flounce follows the perspective of each hem. Narrower flutes
// at the edges keep the ruffle round when the character turns toward us.
function flounce(p,left,right,edgeY,depth,height,count) {
  function at(i) {
    const t=i/count;
    const u=.51*(t*2-1)+.49*Math.sin((t-.5)*Math.PI);
    return [left+(right-left)*(1+u)/2,edgeY+depth*(1-u*u)];
  }
  for(let i=0;i<count;i++) {
    const [x,y]=at(i);
    const [u,v]=at(i+1);
    const w=u-x;
    const dx=(i/count-.5)*height*.8;
    const f=node(p,null,x,y,{r:Math.atan2(v-y,w)});
    const span=Math.hypot(w,v-y);
    P(f,`M${-2-dx} -4 L${span+2-dx} -4 L${span+2} ${height-3} Q${span*.57} ${height+4} -1 ${height-1}Z`,
      H(-2,span+2,'929ac4','eff5ff','fffefa','dce5ff','9b9fcb'),lace,1.1);
    P(f,`M${span*.3-dx} 0 L${span*.75} ${height-3} Q${span*.42} ${height} 1 ${height-2}Z`,'ffffff95');
  }
}

function skirt(body,joint) {
  // Three pivot points give the lace, the dress and the cotton apron different inertia.
  const sway=joint(body,'Hem sway',696,308);
  const under=joint(sway,'Underskirt',696,308);
  P(under,'M604 377 C636 341 647 319 670 306 Q703 312 729 304 C751 310 776 346 797 377 Q771 418 698 418 Q631 415 604 377Z',
    V(368,419,'41416c','555a8d','2e376c'),ink,1.8);
  flounce(under,600,796,376,27,12,19);

  const bell=joint(sway,'Skirt',696,308);
  P(bell,'M660 304 Q696 309 736 302 C758 310 784 340 801 374 Q800 384 786 382 Q779 392 763 389 Q754 401 733 397 Q714 407 694 401 Q670 406 656 399 Q629 401 624 390 Q608 393 605 382 Q593 383 594 375 C607 347 630 324 660 304Z',
    G(677,318,693,402,'0f1637','354175','1a2459','2b386e'),ink,2.1);
  // Alternating highlights and shadows articulate the dark blue box pleats.
  P(bell,'M658 307 Q625 328 596 376 Q600 381 606 378 Q622 346 658 307Z',
    G(616,349,634,362,'445793','20295a','111434'));
  P(bell,'M651 320 Q618 352 605 380 Q607 391 625 388 Q627 363 651 320Z',
    H(606,634,'202951','4a5896','232453'));
  P(bell,'M665 323 Q627 356 624 387 Q631 401 657 398 Q648 367 665 323Z',
    G(626,367,661,383,'0f163e','394981','445491','151939'));
  P(bell,'M669 337 Q664 376 656 396 Q665 404 692 399 Q686 373 695 343Z',
    H(658,694,'19204c','3b4a8c','2b3978','161e47'));
  P(bell,'M693 332 Q709 375 694 399 Q710 404 733 395 Q724 352 715 337Z',
    H(693,734,'141b40','344481','414f94','212552'));
  P(bell,'M715 316 Q729 359 733 395 Q753 400 763 387 Q760 343 715 316Z',
    H(730,766,'141943','323e7e','3b4b91','17204c'));
  P(bell,'M735 307 Q770 339 763 387 Q782 393 786 379 Q776 335 735 307Z',
    H(758,786,'1b2149','3f4c88','292d5d'));
  P(bell,'M742 311 C772 323 786 351 799 375 L787 380 Q778 342 742 311Z',
    H(775,800,'111633','30366b','50629d'));
  L(bell,'M599 370 Q607 376 610 373 Q613 384 627 381 Q635 393 656 391 Q668 399 693 394 Q718 400 732 389 Q751 394 761 381 Q778 385 782 374 Q791 376 797 369',trim,2.5);
  L(bell,'M602 366 Q608 372 612 368 Q617 378 630 376 Q649 394 692 388 Q742 392 762 376 Q774 378 780 369 L794 364','749ee1',1.2);
  for (const [x,y] of [[616,371],[642,384],[674,388],[715,387],[748,382],[772,372],[787,363]]) {
    D(bell,x,y,1.45,'ffdfa0');
  }

  const apron=joint(sway,'Apron',690,310);
  P(apron,'M666 307 Q653 315 622 355 Q617 374 647 378 Q696 400 747 373 Q769 364 744 341 L713 311Z','090e2f80');
  flounce(apron,619,751,350,26,9,15);
  P(apron,'M664 306 Q687 313 710 307 C727 319 740 338 752 351 Q749 358 742 359 Q732 370 721 368 C695 384 640 378 619 352 Q634 327 664 306Z',
    G(690,311,683,379,'99a6d2','e8effe','fffdfb','eff2ff'),lace,1.45);
  P(apron,'M670 313 Q647 338 630 355 Q653 367 661 363 Q650 355 670 313Z',
    H(632,664,'c0ceee','e3eaff','fbfcff','c2cce98a'));
  P(apron,'M676 313 Q668 336 660 348 Q675 340 676 313Z M683 313 Q700 343 697 358 Q703 346 683 313Z','a2b3d955');
  P(apron,'M704 313 Q723 335 728 361 L744 355 Q721 319 704 313Z',
    H(707,742,'d9e5f700','aab9e8','e4ecff'));
  P(apron,'M680 321 C658 352 686 356 667 368 Q698 374 713 361 Q688 367 680 321Z','ffffffd1');
  L(apron,'M625 348 Q660 390 745 350','9bbfe7',1.4);
  L(apron,'M628 347 Q663 384 741 349','fffef9',1.4);
  P(apron,'M666 317 Q682 319 710 314 Q704 307 704 307 L664 307Z','788cbb55');
}

function bodice(lift) {
  const p=node(lift,'Pinafore');
  P(p,'M679 229 L715 234 L715 255 C742 255 747 272 739 289 L734 308 Q701 319 660 311 L661 288 Q653 265 665 259 L679 253Z',
    H(659,742,'1a1f4b','414f8b','273462','121534'),ink,1.85);
  P(p,'M674 248 Q689 253 718 240 L720 259 Q698 269 675 255Z',V(244,264,'956d79','edb29f','fff3db'));
  P(p,'M670 260 Q684 272 709 259 L719 305 Q693 312 667 306Z',
    G(675,263,694,309,'8493c6','edf3ff','fffffc','cddafa'),lace,1.35);
  P(p,'M671 254 Q652 263 663 275 Q655 282 665 287 Q659 294 669 298 L670 306 L676 305 Q669 270 679 259Z',cotton(253,301),lace,1.1);
  P(p,'M679 250 Q689 258 695 257 Q692 266 684 270 Q674 267 671 256Z',cotton(246,270),lace,1.3);
  P(p,'M693 257 Q707 251 716 247 L723 255 Q718 270 703 271Z',cotton(245,269),lace,1.3);
  P(p,'M662 296 Q690 302 734 295 L740 310 Q701 319 657 311Z',
    H(661,738,'1e428d','478be2','1b489e','13214e'),ink,1.6);
  L(p,'M662 307 Q692 313 735 306',trim,1.4);
  for(const x of [672,704]) D(p,x,304,2.1,gold,'8c6041',.65);
  P(p,'M711 261 Q708 272 702 295 L717 301 Q722 293 718 289 Q725 283 721 277 Q732 268 724 260 L721 254Z',
    V(256,300,'bdc5e8','fefdfd','e8eeff','c1c9ec'),lace,1.15);
  L(p,'M709 297 Q711 275 719 259','92acce',1.05);
  L(p,'M716 280 L721 277 M711 290 L717 289','b4c2e4',1.05);
}


function farArm(lift,joint) {
  const reach=joint(lift,'Far reach',678,274);
  const p=joint(reach,'Far sleeve',678,274);
  P(p,'M663 265 Q641 310 631 329 L647 345 Q672 321 681 287Z',
    G(632,302,658,317,'435593','30366a','131935'),ink,1.7);
  P(p,'M665 256 C642 256 641 275 637 283 Q633 294 644 296 L664 304 Q683 284 682 269Z',
    G(646,264,676,284,'5666a7','31396c','171a38'),ink,1.7);
  P(p,'M663 261 Q649 264 644 281 Q644 274 663 261Z','8c9eda');
  L(p,'M638 285 Q650 285 666 300',trim,2.1);
  const hand=joint(p,'Far wrist',640,343);
  // Keep the index finger continuous from the cuff to its pad. The thumb
  // crosses the middle two fingers, so their tips sit in its shadow.
  const contour=`M633 337 Q626 343 617.6 357.9
    C614.8 362.7 618.1 367.9 623.3 364.1
    Q625 367.2 627.85 365.65
    C629.15 367.6 632.2 366.97 634.15 365.1
    Q636.45 365.45 638.22 362.55
    C640.45 365.45 643.3 363.65 642.95 359.2
    Q651.7 356.3 651 346 L649 337Z`;
  P(hand,contour,G(634,343,642,363,'f9d9c7','fff7ec','f7c2ad','dd836d'));
  P(hand,'M633 338 Q625.6 345.1 617.6 357.9 C614.8 362.7 618.1 367.9 623.3 364.1 Q627.3 360.8 630.9 354.9 C627.6 361 626.2 364.4 628.9 366.15 Q631.45 367.6 636.15 361.64 C640.6 356.5 649.3 354.8 644.7 342Z',
    V(337,367,'efb89e','fff6f0','fffaf4','ffe6d7'));
  P(hand,'M623.3 364.1 C626.6 361 628.6 358.4 631.8 352.1 Q627.2 362.9 628.9 366.15 Q626.4 365.5 627.65 361 Q625.8 363.35 623.3 364.1Z M632.1 366.3 Q636.3 361 641.2 357 Q636.85 362.9 632.1 366.3Z M637.7 363.2 Q639 361 642.95 359.2 Q640.3 361 638.7 363.05Z',
    V(352,367,'f5a68b00','e9967d95','bb5848'));
  P(hand,contour,null,'5e2732',1.1);
  // The cuff overlaps the wrist throughout its rotation.
  P(p,'M632 316 Q644 318 659 330 L654 347 Q652 351 647 349 Q643 350 638 345 Q632 345 631 341 Q625 341 625 337Z',
    G(628,324,651,347,'e4edff','ffffff','b3bfdf'),lace,1.18);
  L(p,'M628 333 Q637 334 650 345','6ea8e8',1.3);
  P(p,'M631 322 Q642 323 657 335 L655 340 Q638 329 628 328Z','22315d',ink,.85);
  D(p,642,330,2.35,gold);
}

// The character's left hand is closest to the viewer. The finger webbing
// and the tips share a contour so there are no seams as the fingers open.
function leftHand(sleeve,joint) {
  const hand=joint(sleeve,'Near wrist',752,346);
  const fingers=[];
  // The relaxed and extended poses share anchors. The two sides of each
  // finger travel with the pad, while the web stays closer to the palm.
  const thumb=[-2.85,-.9], web=[-1.1,-.48], index=[-1.05,1.6], middle=[.92,2.15];
  const ring=[2.45,1.2], little=[3.4,.4];
  const gaps=[[0,-.42],[1.63,-.52],[2.78,-.46]];
  function draw(offsets,path,fill,edge,width) {
    const vertices=[];
    P(hand,path,fill,edge,width,vertices);
    fingers.push({vertices,offsets});
  }
  const outline=[
    null,thumb,thumb,web,index,index,gaps[0],middle,middle,
    gaps[1],ring,ring,gaps[2],little,little,null,null
  ];
  const contour=`M741 339
    C738.4 347.3 736.4 355.3 738.8 366.7
    C739.6 370.5 744.4 370.4 744.9 366.4
    Q745.4 362 746.75 363.45
    C749 365.85 750.8 369.5 752.35 372.7
    C753.5 375.4 756.8 375.65 758.1 373.75
    Q758.55 373.1 758.75 372.65
    Q759 373.35 759.58 373.93
    C761.15 375.68 764.02 374.73 764.63 372.45
    L764.85 371.75
    Q765.25 372.2 766 372.32
    C767.74 372.61 769.25 371.19 769.15 369.25
    L769.12 368.35
    Q769.7 368.75 770.31 368.66
    C772.07 368.4 772.65 366.73 772.27 363.95
    C771.45 357.55 768.6 352.05 764.6 347.25
    Q762.25 344 761.2 339Z`;
  draw(outline,contour,
    R(753.35,356,23,'fff4ed',[.44,'fff9f4'],[.69,'fffcf8'],[.89,'ffe3d1'],'f9b69d'));

  // A short, soft cast shadow directly under the lace.
  P(hand,'M739.6 345 L760.5 341 Q765.5 349 767.6 353 L737.9 357Z',
    G(751,344,753,352,'da735b9b','f9b69848','ffdecb00'));
  // Thumb web. Round off the turn from thumb to index finger.
  draw([web,thumb,web,web],
    'M743.9 358.9 C744.9 361.9 743.85 365.4 744.76 366.55 Q745.4 362 746.75 363.45 Q747.7 364.3 749.1 367 C748.4 364.3 745.5 361.4 743.9 358.9Z',
    G(748,359,744,366,'f2957c00','ef92759d','cf7057'));
  // The outer digits foreshorten progressively. Shade each where the
  // fingertips touch, keeping the back of the hand uninterrupted.
  for(const [x,y,w,h,gap] of [
    [758.75,372.65,3.25,11.65,gaps[0]],
    [764.85,371.75,2.52,12.4,gaps[1]],
    [769.12,368.35,2.28,10.7,gaps[2]]
  ]) {
    draw([null,gap,gap],`M${x-w} ${y-h}
      Q${x+.32} ${y-h*.54} ${x-.61} ${y-.05}
      Q${x} ${y-.04} ${x+.66} ${y+.1}
      C${x+1.14} ${y-h*.34} ${x-.15} ${y-h*.78} ${x-w} ${y-h}Z`,
      V(y-h,y,'ffc09a00','ffb19073','f18f7397','bd5c51'));
  }
  // Paint the outline last to keep the fingertip shadows inside the skin.
  draw(outline,contour,null,G(740,352,752,375,'733741','602738','481e31'),1.03);
  return fingers;
}

function nearArm(lift,joint) {
  const reach=joint(lift,'Near reach',727,274);
  const p=joint(reach,'Near sleeve',727,274);
  P(p,'M718 282 C718 302 737 331 745 344 L762 337 Q758 303 743 276Z',
    G(737,313,758,300,'161936','2a3465','404582','171e41'),ink,1.7);
  P(p,'M729 304 Q752 298 753 290 L759 305 Q747 301 729 304Z','0b113a80');
  P(p,'M729 255 C744 252 757 264 757 278 Q763 290 753 294 Q736 297 723 306 Q715 303 716 293 C707 279 719 264 729 255Z',
    R(737,268,36,'5b6eaa','384480','272f5f','141730'),ink,1.75);
  L(p,'M721 300 Q733 291 756 289',trim,2.3);
  P(p,'M739 261 Q756 266 753 282 Q748 271 739 261Z M722 288 Q730 274 729 263 Q723 272 722 288Z','839cde85');
  L(p,'M731 290 L733 286 M725 294 L724 290 M746 288 Q749 284 747 279','171c40',1.15);
  const fingers=leftHand(p,joint);
  P(p,'M726 331 Q744 314 762 316 L767.8 341 C768.6 345.1 765.7 346.7 762 345.35 Q757.5 343.9 753 345.45 Q748 345 744 349 Q738 353 736 348Z',
    H(726,768,'8d9cc7','f6faff','fffefe','c2cee9'),lace,1.22);
  L(p,'M736 345 Q745 335 765 338','6ea8e8',1.25);
  P(p,'M730 336 Q742 324 765 324 L767 330 Q746 330 734 342Z',navy(325,342),ink,.85);
  D(p,750,330,2.6,gold,'916534',.65);
  return fingers;
}

export function dress(body,lift,joint) {
  feet(body,joint);
  sash(body,joint);
  skirt(body,joint);
  farArm(lift,joint);
  bodice(lift);
  const fingers=nearArm(lift,joint);
  const ribbon=joint(lift,'Collar bow',687,268);
  P(ribbon,'M681 268 Q680 283 671 288 L677 289 L680 296 Q687 286 688 272 Q690 293 698 298 L700 289 L708 287 Q696 280 695 265Z',
    G(674,266,690,292,'245fcd','64c8ff','286de4','254797'),ink,1.2);
  bow(ribbon,687,268,.89,-.05,.96);
  return fingers;
}

// The cap curves around the hairline, behind the tuft and above the ear fin.
export function headdress(head,joint) {
  const p=node(head,'Lace headband');
  P(p,'M636 86 C676 24 784 20 813 145 L787 141 Q748 27 636 86Z',
    G(691,50,758,100,'15254d','5267ad','152043'),ink,1.85);
  P(p,'M635 79 Q627 66 642 59 Q641 46 661 43 Q669 29 685 34 Q699 20 715 29 Q733 17 747 33 Q768 27 778 47 Q799 45 802 68 Q825 73 818 93 Q833 102 819 120 L808 137 L790 124 C768 52 687 39 635 79Z',
    G(704,30,701,85,'ffffff','e4edff','b5c4ea','f5fbff'),ink,1.65);
  // Crisp, alternating light and shade on each turned pleat.
  const folds=[
    [642,59,649,70,638,66],[661,43,664,64,650,51],[685,34,681,56,670,47],
    [715,29,703,57,699,40],[747,33,724,62,733,43],
    [778,47,749,72,764,52],[802,68,769,89,784,72],[818,93,785,109,803,87],
    [819,120,795,125,807,110]
  ];
  for(const [x,y,bx,by,hx,hy] of folds) {
    P(p,`M${x} ${y} Q${x+2} ${hy} ${bx} ${by} Q${hx} ${hy} ${x} ${y}Z`,
      G(x,y,bx,by,'98abcd','b6c8e9','7082b2'));
    L(p,`M${x} ${y} Q${hx} ${hy} ${bx} ${by}`,'8695b8',1.1);
  }
  P(p,'M632 84 C675 32 779 37 810 141 L795 145 C761 51 688 47 632 84Z',
    G(680,55,768,108,'141d46','33549d','19245b','132060'),ink,1.6);
  L(p,'M648 72 C688 43 768 51 800 135','7cbdff',2);
  L(p,'M692 57 Q711 55 730 63','d8eeff',1.5);
  P(p,'M746 35 Q759 27 774 46 Q758 36 750 40Z M780 50 Q797 49 800 66 Q789 55 781 56Z','ffffff');
  const tie=joint(head,'Hair ribbon',799,137);
  P(tie,'M794 135 Q804 158 821 156 L808 166 Q819 172 820 178 Q790 164 789 140Z',
    G(796,142,812,172,'122973','428ef9','1e429a'),ink,1.45);
  bow(tie,797,136,.82,.38,1.08);
}

