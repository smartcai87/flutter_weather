// 大肥鱼的美术与动作改编遵循 CC BY-NC-SA 4.0。完整署名、来源和上游授权见 README.md 和 licenses/。
// Draw in the coordinates of the upper middle view on the supplied 1536 x 1024 sheet.
import {
  board, node, clip, path as P, ellipse as E, dot as D, line as L,
  grad as G, radial as R, timeline, machine, save,
} from '../nori_rive/vector.mjs';
import { nightLayers } from '../nori_rive/weather.mjs';
import { dress, headdress } from './dress.mjs';

const art = board('Dafeiyu', 540, 540);
// Preserve a short credit on the root even when the .riv is moved separately.
node(art, 'Art · 上善无形 / ZipZipPipe / YunYueSama (https://github.com/YunYueSama/codex-deepseek-pet) / xiaoweigen · CC BY-NC-SA 4.0 · See NOTICE.txt');
const stage = node(art, 'Framing', -506, 19);
const j = {};
function joint(parent, name, x = 0, y = 0, opts) {
  const handle = node(parent, name, x, y, opts);
  j[name] = handle;
  return (x || y) ? node(handle, null, -x, -y) : handle;
}
const ink='121843', strand='14266b', skinEdge='8f4944';
const V=(y,v,...colors)=>G(0,y,0,v,...colors);
const H=(x,u,...colors)=>G(x,0,u,0,...colors);
const glow=(p,x,y,size,color)=>D(p,x,y,size,R(x,y,size,color,color.slice(0,6)+'00'));
const body=joint(stage,'Hop');

// Flexible spine. Outlines, fins, ventral stripe and highlights share the same traveling wave.
const spine=[];
const tail=joint(body,'Tail flick',726,379);
const sway=joint(tail,'Tail sweep',726,379);
const fin=(d,fill,edge=null,width=1)=>P(sway,d,fill,edge,width,spine);
fin('M700 354 C740 322 787 396 807 406 C843 426 866 428 894 419 C872 388 910 345 937 341 Q942 340 940 346 Q932 360 938 373 C955 355 986 360 1001 348 Q1008 344 1004 355 C993 400 955 442 908 432 C834 482 743 462 700 379Z',
    G(845,364,814,456,'19285a','1e377e','243f95','3455b9','253b8d'),ink,2.1);
fin('M724 365 C774 425 812 454 890 442 C833 468 749 448 724 389Z',
    V(401,457,'9089b7','c0bcdb','f4f3fc','e6e3f5'));
fin('M755 383 C798 411 850 436 894 419 Q884 430 875 433 C821 443 779 419 755 383Z',
    G(850,411,845,443,'101d58bf','426cd870','487cff00'));
fin('M896 421 C877 393 903 352 939 343 Q931 358 938 375 C957 352 990 363 1003 349 Q1001 389 958 420 Q936 436 906 430 L897 437 Q899 427 896 421Z',
    R(924,415,87,'559ff9','3269db','203c9c','152771'));
fin('M898 417 Q881 373 935 346 Q898 371 898 417Z', '96c7ff60');
fin('M905 413 Q925 360 989 357 Q937 370 905 413Z', '719fff70');
fin('M894 419 Q888 413 890 397 M938 374 Q926 387 915 410 M897 408 Q900 386 917 365 M924 418 Q971 397 988 372 M942 422 Q962 415 975 399',null,'142f857f',1.25);
fin('M844 431 Q862 433 875 429 Q862 438 844 431Z','7699ff6e');
fin('M946 382 Q956 369 984 362 Q966 370 946 382Z M899 388 Q903 369 922 356 Q907 371 899 388Z','abdbff8c');
fin('M933 393 Q937 387 942 387 Q940 392 933 393Z M904 396 Q906 391 909 391 Q908 395 904 396Z','c9eaffc2');

// Back hair, arranged as overlapping locks. The head and the roots share a collar pivot.
const lift=joint(body,'Breath',695,345);
const tilt=joint(lift,'Lean',701,245);
const nod=joint(tilt,'Nod');
const head=joint(joint(nod,'Lift'),'Head',701,245);
const back=joint(head,'Long hair',742,140);
const hairDark=V(196,404,'13255d','12225c','1c368e','2953b8','4a96ed');
P(back,'M629 180 C647 106 705 44 764 57 C839 51 861 130 859 169 C857 228 916 228 900 278 C929 317 903 333 894 349 Q899 360 910 355 Q905 382 870 368 C878 392 850 396 835 416 Q811 437 794 399 Q760 418 726 407 C697 411 615 405 614 353 Q591 306 623 252 Q645 225 629 180Z',hairDark,ink,1.7);
P(back,'M640 182 Q692 95 800 132 C815 169 821 316 796 353 Q804 386 831 363 C816 393 784 397 758 376 L633 379 Q627 256 640 182Z',
  R(714,263,145,'060f38','101945','1e3f91'));
P(back,'M763 271 Q771 322 742 335 C778 339 771 382 808 384 Q781 398 761 371 Q778 395 792 398 Q755 407 724 363Z','0d1e52aa');

const far=joint(back,'Far locks',646,207);
P(far,'M645 176 C640 231 594 255 616 292 Q603 273 650 238Z',
  V(209,288,'15296f','2b57b7'),ink,1.65);
P(far,'M650 185 C648 250 606 272 596 295 Q578 337 621 346 C643 355 627 382 606 374 Q622 399 656 381 L674 250Z',
  G(629,247,604,346,'142b72','203f94','3971d6','56a6ff'),ink,1.7);
P(far,'M649 207 C660 251 608 281 609 318 Q600 306 606 296 C613 276 645 245 649 207Z','1a2c77');
P(far,'M609 317 Q606 337 623 345 Q595 338 609 317Z','324eb8');
P(far,'M604 287 Q588 312 601 330 Q592 307 604 287Z','86c5ff94');
P(far,'M667 222 C672 259 619 281 612 317 C605 342 609 366 590 353 C591 372 607 380 621 370 Q627 387 601 383 Q611 404 637 395 Q643 399 629 402 Q646 416 663 398 Q678 377 679 331 L674 250Z',
  G(657,236,615,379,'15255d','294ab3','3567d5','498cf5','71c4ff'),ink,1.75);
P(far,'M656 259 C636 301 590 358 624 342 Q645 336 639 306 C637 340 622 324 632 303Z',
  V(262,348,'142564','2555be','3282f0'));
P(far,'M628 384 Q648 368 646 332 C633 360 632 366 628 384Z','87bcff85');
L(far,'M619 370 Q632 359 625 341 M636 396 Q653 390 651 366 M609 391 Q623 397 628 391','1c50aa',1.1);
P(far,'M622 330 Q618 350 614 350 Q610 350 622 330Z','b3dcff63');
P(far,'M600 367 Q607 369 613 361 Q607 371 600 367Z','e1feff85');

// Right-hand outer loop, then the lower curls which move a beat later.
const outer=joint(back,'Outer ribbon',813,175);
P(outer,'M849 150 C852 244 909 230 901 277 Q891 262 865 249 C832 235 822 188 822 178Z',
  V(158,273,'182e76','253e94','4a76df'),ink,1.9);
P(outer,'M855 218 C873 274 947 287 909 334 Q896 348 868 345 L845 286Z',
  V(247,340,'173375','254cb4','4076da','599df4'),ink,1.8);
P(outer,'M872 260 Q906 283 903 300 Q902 312 891 319 C898 295 866 282 862 266Z','192f79');
P(outer,'M891 268 Q932 299 911 322 Q919 299 891 268Z','76a9ff75');
P(outer,'M856 330 Q877 354 897 347 C891 354 894 359 910 354 Q900 384 862 371 L828 350Z',
  G(859,334,886,377,'173270','264aa6','447ada','76bdff'),ink,1.85);
P(outer,'M865 336 Q893 369 907 358 Q891 378 865 358Z','5289ff8a');
L(outer,'M874 361 Q890 371 903 365 M865 357 Q866 370 878 372','2953b3',1);
const end=joint(back,'Low curl',814,277);
P(end,'M799 261 C817 288 817 305 803 319 C771 357 816 345 794 379 Q782 392 766 374 C772 399 797 402 807 392 C786 427 841 442 869 391 Q856 400 855 389 Q871 389 880 368 Q898 319 836 272Z',
  G(832,284,812,424,'0e1c58','173988','2853b7','376dd0','70bdff'),ink,1.9);
P(end,'M818 353 Q792 377 801 398 Q809 427 846 410 Q813 435 806 405 Q806 388 822 384 Q806 380 818 353Z',
  V(348,421,'1b339c','437ce8','539cff'));
P(end,'M811 410 Q830 424 853 401 Q830 433 811 410Z','9acfff8f');
L(end,'M815 418 Q795 412 807 392 Q787 416 767 375 M855 389 Q833 405 846 379','233f96',1.32);


const main=joint(back,'Windward locks',794,186);
P(main,'M682 104 C699 38 781 38 815 66 C879 113 851 183 865 213 C878 254 912 273 900 307 Q895 330 878 334 Q886 355 903 342 Q892 370 864 360 Q881 395 847 397 Q831 397 836 413 C804 411 810 381 794 381 Q760 370 788 319 C803 290 774 273 789 219 L740 203Z',
  G(810,51,793,405,'26367e',[.15,'2e48a5'],[.39,'253884'],[.58,'2846a1'],[.79,'3671e1'],'65b8ff'),ink,1.93);
P(main,'M735 57 C856 24 866 149 859 180 C859 260 906 265 897 311 C890 277 850 266 842 219 C829 167 839 93 735 57Z',
  V(50,301,'4b6cc950','4461b862','3258c07c','2348ad'));
P(main,'M782 210 Q804 206 816 196 C793 258 848 280 818 333 Q793 357 808 379 C777 345 824 320 806 282 Q778 231 782 210Z',
  V(199,380,'0b1749','1b337a','204cb7','4382e7'));
P(main,'M822 171 C843 283 879 286 855 339 C849 364 823 372 846 393 C832 389 817 369 835 345 Q854 319 836 289 C816 252 805 215 822 171Z',
  V(184,393,'162769','28459c','3673db','539cfa'));
P(main,'M856 230 C860 264 925 314 873 337 Q875 344 891 350 C868 350 857 325 874 312 Q890 297 856 230Z',
  V(236,352,'1d3285b8','1b45a886','2a6bd4'));
P(main,'M787 313 C789 347 761 357 795 379 Q780 373 775 360 Q774 342 787 313Z','83b8ff61');
P(main,'M779 325 C777 300 780 289 765 269 Q750 248 772 214 Q778 270 794 309 Q806 347 776 352 Q797 339 779 325Z',
  G(783,218,791,350,'111f65','214392','3667c0','598cf4'),strand,1.3);
P(main,'M755 236 Q749 284 774 303 Q762 300 756 287 Q751 284 741 285 L738 222Z','183178');
P(main,'M806 367 C802 387 824 382 820 402 Q817 398 811 397 Q817 410 836 414 C825 393 841 387 851 380 C856 380 874 362 863 337 Q862 363 831 368 Q812 376 823 389 Q802 385 806 367Z',
  V(341,415,'3587ec','62bbff','72c4ff','3164c9'));
P(main,'M851 394 Q877 385 862 358 Q888 367 899 349 Q887 364 870 354 Q874 389 851 394Z','98daff8f');
P(main,'M862 294 C869 338 840 366 841 366 Q846 358 850 345 Q859 332 862 294Z','88cdff76');
P(main,'M794 336 Q781 362 801 366 Q787 355 794 336Z M825 337 Q817 360 822 359 Q827 352 825 337Z M822 367 L825 362 Q828 365 822 367Z','95d9ff98');
L(main,'M810 139 C835 162 816 225 846 267 M878 333 Q851 351 881 355 M845 383 C857 378 865 365 860 350 M782 366 C773 341 800 337 795 304',
   '162e7fba',1.18);
P(main,'M746 55 C777 50 812 60 831 97 Q794 59 746 55Z','a1b6ff45');
P(main,'M825 114 Q849 155 842 185 Q843 141 825 114Z M866 270 Q900 302 878 321 Q891 300 866 270Z','7b9ff44e');
P(main,'M832 312 Q822 352 808 351 C821 346 820 323 832 312Z M818 331 Q816 342 811 343 Q811 335 818 331Z','8fc5ff4a');
P(main,'M820 365 Q830 366 846 354 Q824 377 820 365Z M815 389 Q835 413 834 409 L818 402Z','92d6ff68');
P(main,'M787 90 Q809 100 816 116 Q808 113 795 108 Q780 96 787 90Z M811 100 Q827 114 829 129 Q822 124 818 118Z M828 126 Q833 130 835 137 Q831 135 828 126Z',
  '7590f34c');
P(main,'M837 173 C836 242 883 269 865 320 Q865 288 844 254 Q815 208 837 173Z',
  V(173,320,'0c205900','1635787e','2970d159','64b9ff2b'));
P(main,'M807 277 C838 311 809 340 800 356 Q805 335 816 321 Q823 308 807 277Z M862 279 C893 310 866 343 859 345 C866 326 881 318 862 279Z',
  V(277,350,'99bdff08','82caff73','d4f8ff63'));
P(main,'M847 256 Q854 263 859 275 Q848 269 847 256Z M834 254 Q841 257 842 267 Q838 266 834 254Z M854 280 Q859 286 859 291 Q855 289 854 280Z',
  'a3d9ff4c');

const leftFingers=dress(body,lift,joint);

// A narrow distant eye and a wider near eye establish the 45 degree view.
const crown=joint(head,'Crown',708,117);
P(crown,'M604 199 C604 136 645 53 724 51 C797 42 830 110 818 177 C794 193 785 231 766 242 L708 248 L619 221Z',
  R(737,76,167,'344bb0','243f92','1a2e70','0d183d'),ink,1.75);
P(crown,'M650 124 Q612 161 629 221 Q649 245 691 246 Q708 251 746 239 L800 179Z','0f1b44');
// Face contours follow the marked three-quarter view. The far cheek and eye
// are foreshortened and the two sets of lashes point in opposite directions.
P(head,'M629 182 C630 132 674 117 725 135 Q769 170 744 215 Q736 237 718 241.5 C705 245 696 246.8 681 245.8 Q665 244.5 651 236.7 Q641.5 232 641 221 Q639 202 629 182Z',
  R(686,198,77,'fffaf5',[.54,'fff7f0'],[.78,'fff4eb'],[.93,'fddac8'],'ef9784'),'5a3039',1.44);
P(head,'M632 180 Q639 151 643 145 Q644 175 664 192 Q659 176 683 196 L690 166 Q695 140 698 157 Q704 169 721 176 C717 148 684 115 648 121Z',
  V(141,192,'c15a4c','f4a284a3','f2a59626'));
P(head,'M636 190 Q645 198 644 214 Q647 227 652 232 Q639 224 636 190Z','e77a642a');
P(head,'M728 200 Q724 214 713 223 Q722 227 726 223 Q720 233 713 234 Q728 240 744 208Z',
  V(199,236,'ee957000','f49a7468','f99b6d39'));
glow(head,648,216,13,'ff97784d');
glow(head,712,217,19,'ff956476');
glow(head,701,220,17,'ffad7c2b');

const regular=joint(head,'Gaze');
const awake=joint(joint(regular,'Startle',680,205),'Awake',680,205);
const open=joint(awake,'Open');
const eyes=joint(open,'Blink',680,205);
const drowsy=joint(regular,'Drowsy',0,0,{a:0});
const shut=joint(awake,'Closed',0,0,{a:0});
const happy=joint(head,'Delight',0,0,{a:0});
const sclera=V(182,212,'988593',[.38,'faf7fa'],'fffdfb');
const irisFill=V(181,212,'091139',[.30,'132966'],[.44,'102060'],[.73,'2776ca'],'72c9ff');
const pupil=V(189,202,'050d2e','050e3e','0f2b68');
const rim=V(181,213,'060923','0a1642','243d72','6784a1');

// Far eye. The iris is narrower at the bottom and leans towards the nose.
const farLid=node(eyes,'Far eyelid');
P(farLid,'M637 189 Q642 178 651 181 Q659 184 660 203 Q661 213 654 212 Q644 212 637 189Z',sclera);
P(eyes,'M640 188 Q646 192 658 195 L654 184 Q646 179 640 188Z','5c526e59');
const farEye=joint(open,'Iris0');
clip(farEye,farLid);
P(farEye,'M646.1 188 C646 179 654.4 181 657.6 191 Q661.6 208 656.3 211.3 Q653.3 212.4 651.5 210.4 C648.2 207 646.1 195 646.1 188Z',
  irisFill,rim,1);
P(farEye,'M649.6 186 Q655 184 657 191 Q653 190 648 193Z','304d8a70');
P(farEye,'M649 198 Q651 206 658.2 199 Q659 211 654.5 211.4 Q650 211.1 649 198Z',
  V(197,211,'135baf','4097eb','86d9ff'));
E(farEye,654.6,207.5,3.1,3.7,'8cdaff8a');
P(farEye,'M652 191 C655 187 656.6 194 656.2 199 Q655 205 653.1 201 Q651.5 197 652 191Z',pupil);
E(farEye,651.7,189.2,1.65,2.45,'f8fdff');
D(farEye,654.3,192.5,1.06,'f4feff');
D(joint(farEye,'Catchlight0'),652,188.8,2.6,'ffffff28');
P(eyes,'M629 188.8 Q633 188 637 182 Q638.5 181 637.3 179.4 L641.5 181 Q638.5 179 638.6 176 Q639.7 178.2 644 177.8 Q654.2 177.8 660 191.8 C655 186 648.5 181 643 186 Q639 190 643 202.2 L638 193.5 Q633.7 190 629 188.8Z',
  H(629,660,'47191e','1a0919','060b26','312031'));
P(eyes,'M630.5 189 Q637 187.2 643 182 Q638 186 640 196Z','360f16');
P(eyes,'M644 173.2 Q649 172.5 652.2 177.1 Q648 174.9 644 173.2Z','de8468');

// Near eye. Keep the lower rim light and the reflections together near the upper lid.
const nearLid=node(eyes,'Near eyelid');
P(nearLid,'M688 188 C697 174 718 179 727 191 Q724 208 707 212 Q690 214 688 188Z',sclera);
P(eyes,'M693 182 Q712 178 728 191 L725 199 Q708 188 692 191Z','6756714d');
const nearEye=joint(open,'Iris1');
clip(nearEye,nearLid);
P(nearEye,'M692 191 Q693 181.5 701 180.8 C714 179.4 717.6 191 714.9 200.1 Q713.7 207.3 706.8 211.5 Q700 212.5 697.1 211.1 C692.4 207.8 691.3 198.4 692 191Z',
  irisFill,rim,1.15);
P(nearEye,'M693.6 187.5 Q701 179 709 184 Q713 186 713.8 191 Q707 189 704 191 Q697 193 693.6 190Z','35559b7b');
P(nearEye,'M693.5 197 Q698.3 191.8 705 196 Q711.5 195.3 714 202 Q712 207 706.4 211.2 L698.1 211.1 Q694 207 693.5 197Z',
  V(195,211,'1a52ad','398deb','67bfff'));
P(nearEye,'M697.5 210.5 Q696.4 205 702.4 202 Q708 203 708.5 209.4 Q706 212 698.8 211Z',
  V(202,211,'6ebdff83','85d8ff','77caff'));
E(nearEye,702.2,195.8,3.25,6.6,pupil);
D(nearEye,697.6,188.4,2.47,'fcfeff');
D(nearEye,702.1,191.4,1.42,'f7fcff');
D(joint(nearEye,'Catchlight1'),697.7,188.4,3.4,'ffffff34');
P(eyes,'M685.9 183.7 Q693 174.6 705.4 176 Q714 177.7 720.8 173.6 L716.7 177 Q726.8 182.7 737.5 189.4 C733.4 190.4 729.6 196.7 723.8 203 Q726.8 196.5 724.8 192.9 Q713.2 181.6 700 183.1 Q693 183.2 686 190 Q687 186 690 183.5Z',
  H(685,737,'813428','1b0919','060921','100716','421016'));
P(eyes,'M709.6 177.4 Q718.8 176 722.6 170.6 Q720.2 175.8 715.7 178.5Z M715.1 177 Q723.1 181 729 182.3 Q733.1 186.5 737 189 L730 189Z','220b14');
P(eyes,'M687.5 178 Q693 169.5 705.5 173 C697 173 691.7 176.5 687.5 178Z','e18467');
for(const lid of [shut,drowsy]) P(lid,'M635 199 Q648 210 659 201 C654 208 643 210 635 199Z M687 201 Q706 211 727 198 C718 209 701 211 687 201Z','391628');
P(happy,'M636 201 Q646 182 659 200 Q646 190 636 201Z M687 200 Q702 178 723 194 L727 191 Q726 197 722 198 Q700 190 687 200Z','301126');
glow(happy,650,215,11,'ff646058');
glow(happy,710,216,15,'ff75674a');
const lips=joint(head,'Lips');
const lip=joint(lips,'Resting lips');
P(lip,'M668.7 229.1 Q670.4 225.3 675.7 230.1 Q671.7 228.8 668.7 229.1Z','ce655a');
const smile=joint(head,'Smile',0,0,{a:0});
P(smile,'M666 226.5 Q671 229 677.4 226 Q674 235 671.8 234 Q668 234 666 226.5Z','933848','9d3947',.9);
P(smile,'M668.7 231.2 Q671.4 229.5 675.1 230.6 Q672.6 236.9 668.7 231.2Z','ff9d97');
const speaking=joint(lips,'Syllable',672,228,{a:0});
P(speaking,'M666.4 226 Q671 224 677.2 226 Q676.4 234 672 234.4 Q667 234.4 666.4 226Z',
  V(225,235,'772936','b04d58','ff787f'),'a14a4e',.85);
P(speaking,'M668.1 231 Q671 229 675.7 230.7 Q672.3 236.8 668.1 231Z','ff958d');
P(speaking,'M667.3 226 Q671 225 676.1 226 L675 227 Q671 227.4 668 226.8Z','fffbf4');

// Small curls either side of the jaw. Foreground bangs hide their roots.
const curlL=joint(head,'Far forelock',618,180);
P(curlL,'M602 165 Q604 210 621 228 C638 244 619 267 629 272 Q644 284 655 267 Q647 273 647 263 C658 243 626 237 632 207 L627 161Z',
  V(173,276,'1c337e','17275d','213886','3a77d5','71c7ff'),ink,1.55);
P(curlL,'M627 222 Q644 240 634 263 Q646 257 641 247 Q648 256 646 267 Q642 273 637 275 C650 273 659 266 643 246Z','1728668c');
L(curlL,'M624 222 Q638 236 629 253','577ee69c',1.25);

const curlR=joint(head,'Near forelock',760,187);
P(curlR,'M783 175 C792 217 749 233 766 268 Q757 263 756 253 Q760 280 746 275 C715 271 725 228 745 205Z',
  G(760,187,735,277,'233d8c','1a2d75','1d377f','366bcb','65baff'),ink,1.7);
P(curlR,'M778 203 C782 223 744 249 762 268 Q761 274 751 265 Q740 261 750 238Z','13265d8c');
P(curlR,'M746 233 C733 244 711 274 745 287 Q734 273 748 262 Q739 270 746 281 Q757 286 765 277 Q748 279 754 253 Q758 219 786 205Z',
  G(747,224,731,285,'142455','1f3d92','3564c3','5eaffc'),ink,1.65);
P(curlR,'M746 236 Q720 269 741 279 Q727 268 746 236Z','97d2ff5f');
P(curlR,'M748 250 Q740 279 762 277 Q753 278 752 266Z','477ccf');
L(curlR,'M751 238 Q765 224 767 216 M735 272 Q731 265 738 255','547ed67f',1);

// Three broad locks frame the cheeks. Draw the long centre tip over the forehead
// and eyebrows over the bangs, as in the supplied view.
const fringe=joint(head,'Fringe',690,94);
P(fringe,'M705 66 C753 54 792 113 781 194 Q781 218 764 239 Q768 232 768 213 Q762 230 750 237 Q743 241 739 241 Q748 230 748 225 Q727 240 715 233.7 Q725 231.4 729 219.5 Q722 222.5 715 222 C726 215 733 199 732 188 Q702 165 695 138 Q695 164 681 186 L681 172 L677 183 Q678 189 683 194.8 Q668 194 660 181 Q662 188 664 191.4 Q646 177 643.5 145 Q634 166 635 190 C638 200 644 209 644.4 217.7 Q639 217 632 212.7 Q638 226 646 230 Q625 226 619 211 Q619 221 625 226 Q614 224 613 201 Q607 189 606 176 Q604 194 609 204 C580 186 600 79 664 68 Q684 62 705 66Z',
  V(61,234,'1b3383',[.18,'2c48a5'],[.47,'3d54ab'],[.74,'6065a7'],'2c4083'),'141c54',1.55);
P(fringe,'M646 121 C634 150 629 172 635 190 C638 201 642 214 644 217 Q601 196 609 150 C621 96 639 91 648 88Z',
  G(620,118,641,203,'273b92','4058ae','4556a2','7470ad'));
P(fringe,'M652 81 Q612 105 601 166 Q617 118 641 110 Q616 136 611 171 Q627 103 652 81Z',
  V(87,163,'768ddd00','748ddd95','6e81d600'));
P(fringe,'M626 195 C619 153 640 94 668 84 Q646 90 634 128 Q624 153 626 195Z','17296a9c');
P(fringe,'M703 68 Q753 55 778 151 Q749 106 734 103 Q720 85 703 68Z','1d3486b8');
P(fringe,'M731 188 C744 153 722 98 691 81 C726 99 735 162 731 188Z','212969b6');
P(fringe,'M644 144 C644 104 657 86 679 83 C695 106 702 138 682 183 L681 171 L676 183 L682 194 Q667 193 658 176 Q658 180 662 189 Q647 174 644 144Z',
  V(87,195,'314ba4',[.56,'465bb1'],[.83,'6d6eae'],'a08db4'));
P(fringe,'M654 128 Q655 148 678 169 Q661 160 654 145Z','1f316a6b');
P(fringe,'M644 145 Q647 176 663 191 Q657 180 654 165 Q662 189 682 194 Q675 184 672 166 L676 179 L681 164 L681 185 Q694 160 695 133 Q691 153 675 147 Q650 150 644 145Z',
  V(142,196,'6467a200','8981b4b3','bc96b773'));
P(fringe,'M696 138 Q707 158 731 184 Q736 171 722 139Z',
  V(139,183,'5268ac00','7071a7da'));
P(fringe,'M765 149 Q789 202 762 224 L749 234 L752 223 Q728 240 716 234 C746 225 758 172 765 149Z',
  G(731,219,775,175,'616ab5','5666b4','30499d'));
P(fringe,'M729 217 Q740 213 745 199 C742 212 734 218 716 222 Q723 222 729 217Z','272b6a90');
P(fringe,'M652 119 Q661 126 671 121 Q682 109 676 132 Q668 132 661 138 Q652 138 652 119Z',
  V(115,139,'93abff20','8da5ef79','91a7fc47'));
for(const [x,y,r] of [[650,128,2],[681,126,2.8],[701,125,2.2],[707,122,3.5],[716,118,3.6],[732,114,2.7],[740,111,3.6]]) {
  const streak=node(fringe,null,x,y,{r:x<690?.08:-.49});
  E(streak,0,0,r,r*2.35,'accaff42');
}
L(fringe,'M643 148 Q642 102 669 85 M653 114 Q652 155 678 169 M695 144 Q695 114 688 100 M693 82 Q739 116 732 183 M713 68 Q769 82 778 162','1022668c',1.13);
P(fringe,'M631 159 Q639 147 651 155 Q640 152 631 159Z M682 155 Q694 143 717 156 Q697 150 682 155Z','192564e0');
// Only the lash tips cross the outer locks. Use the blink node here too.
P(eyes,'M628.5 188.9 L637 185 L637.6 194 Q635.4 191 628.5 188.9Z',
  H(629,638,'54161e','310b11','240e1a'));
P(eyes,'M712 178 Q716 178 721.9 173.4 L718 178.1 Q726 185 738 189.5 Q731.6 191.5 724.2 202.2 Q730.2 191 712 183Z',
  H(712,737,'0a091b','1b0712','401018'));
const ear=joint(head,'Ear fin',777,171);
P(ear,'M779 152 C791 166 817 187 838 191 Q833 200 818 199 Q816 206 806 205 Q803 211 794 207 Q786 214 781 202 L779 210 Q772 207 776 184Z',
  V(155,209,'192e71','2c4ba6','263d97','e2f4ff','f6fdff'),ink,1.85);
P(ear,'M779 158 Q812 184 836 192 Q819 197 809 190 Q794 189 788 186 L777 190Z',
  V(155,193,'10245c','203984','365acf'));
P(ear,'M780 187 Q787 191 791 188 Q797 194 804 192 Q817 197 834 193 Q826 201 812 197 Q811 205 803 203 Q798 207 793 205 Q787 211 782 201Z','f7ffff');
P(ear,'M819 199 Q806 199 794 191 Q804 200 817 200Z M807 205 Q795 204 788 193 Q792 204 804 206Z M795 207 Q784 206 782 193 Q782 204 792 208Z','7faae6');
headdress(head,joint);
const sprout=joint(head,'Ahoge',706,66);
P(sprout,'M700 68 C713 7 655 26 629 67 Q619 81 625 57 C639 20 732 -13 708 64 Q711 62 720 62 Q715 69 704 71Z',
  G(640,36,712,49,'102464','2543a2','3c59b5','1e3383','142661'),ink,1.85);
P(sprout,'M636 41 Q669 14 690 22 C678 21 659 32 656 34 Q660 28 667 26Z','657dcd83');
P(sprout,'M684 22 Q703 20 709 39 Q703 27 684 22Z','a0b1ff61');
P(head,'M682 71 Q695 58 705 65 Q734 51 751 75 Q736 59 708 69 Q692 65 682 71Z','14285f');


// All the secondary effects are vector paths inside the Rive artboard.
function glint(parent,x,y,s,fill='fffce3') {
  const p=node(parent,null,x,y,{sx:s,sy:s});
  P(p,'M0 -1 Q.12 -.13 .84 0 Q.12 .12 0 1 Q-.12 .12 -.84 0 Q-.12 -.13 0 -1Z',fill);
}
function bead(parent,x,y,s,tilt) {
  const p=node(parent,null,x,y,{sx:s,sy:s,r:tilt});
  P(p,'M0 -1 C.09 -.7 .65 -.21 .65 .25 C.65 1.08 -.65 1.08 -.65 .25 C-.65 -.21 -.12 -.7 0 -1Z',
    V(-1,.85,'f8ffff','88ddff','529bff','aafaff'),'eafcff',.095);
  E(p,-.23,.12,.13,.23,'ffffff');
}
const fun=joint(stage,'Splash',0,0,{a:0});
const stars=[
  [580,173,13],[848,97,12],[538,219,14],[904,190,17],[542,335,10],
  [793,67,7],[945,269,9],[868,321,11],[570,117,8],[618,94,6],[913,331,7],
];
stars.forEach(([x,y,size],i)=>{
  const p=node(fun,'Splash '+i,x,y);
  j['Star'+i]=p;
  if (i%3===0) {
    D(p,0,0,size,R(-size*.2,-size*.3,size*1.25,'b6e6ff24','85e5ff64','69b8ffbe','f8ffffdd'),'f5feff',1.6);
    L(p,'M-8 -1 Q-7 -6 -2 -8','ffffff',2.2);
    glint(p,size*.63,size*.59,size*.43,'ffffff');
  } else {
    glint(p,0,0,size+2,'fffbe8');
    glint(p,0,0,size,V(-1,1,'fffa73','ffbc39','ff924f'));
    glint(p,0,-1,size*.46,'fffce0');
  }
});
const rain=joint(stage,'Rain',0,0,{a:0});
const drops=[
  [555,51,8],[585,178,5],[561,283,7],[597,362,8],[623,3,6],[854,10,6],
  [902,68,10],[952,121,6],[940,236,7],[985,176,9],[870,181,7],[798,6,6]
];
drops.forEach(([x,y,r],i)=>{
  const p=node(rain,'Rain '+i,x,y);
  j['Rain'+i]=p;
  bead(p,0,0,r,.23);
});
const beads=joint(head,'Dew',0,0,{a:0});
bead(beads,770,130,6,.22);
bead(beads,627,126,4,.35);
bead(beads,842,192,4,-.21);
bead(beads,819,268,5,-.18);
glint(beads,845,180,3);
const gleam=joint(head,'Sun fleck',746,106);
glint(gleam,746,106,5,'e1fbffbf');
glint(gleam,753,109,2,'e1fbffbf');

// Authoring helpers. Node angles are radians, times are frames at 60 fps.
const K=v=>[[0,v]];
function sample(frames, fn, stride=5) {
  const list=[];
  for(let f=0;f<frames;f+=stride) list.push([f,fn(f)]);
  list.push([frames,fn(frames)]);
  return list;
}
function ease(...keys) {
  const result=[keys[0]];
  for(let i=1;i<keys.length;i++) {
    const [f,a]=keys[i-1], [g,b]=keys[i];
    if (a!==b) {
      const steps=Math.min(12,Math.ceil((g-f)/3));
      for (let k=1;k<steps;k++) {
        const frame=Math.round(f+(g-f)*k/steps), t=(frame-f)/(g-f);
        result.push([frame,a+(b-a)*t*t*(3-2*t)]);
      }
    }
    result.push(keys[i]);
  }
  return result;
}
const tau=Math.PI*2;
const cycle=(f,p,lag=0)=>Math.sin(tau*(f-lag)/p);
const oscillate=(amount,period,lag=0,base=0)=>sample(360,f=>base+amount*cycle(f,period,lag),8);
const idle=timeline('Breathe',360);
idle.add(j.Breath,{y:oscillate(1.84,180,4,345)})
  (j.Head,{r:sample(360,f=>.025*cycle(f,360)+.01*cycle(f,180),6),y:oscillate(1.4,180,0,245)})
  (j['Long hair'],{r:oscillate(.033,180,30)})
  (j['Far locks'],{r:oscillate(.041,180,38)})
  (j['Outer ribbon'],{r:oscillate(.048,180,48)})
  (j['Windward locks'],{r:oscillate(.045,180,42)})
  (j['Low curl'],{r:oscillate(.078,180,55)})
  (j['Near forelock'],{r:oscillate(.067,180,29)})
  (j['Far forelock'],{r:oscillate(.076,180,34)})
  (j.Ahoge,{r:oscillate(.073,120,11),sy:oscillate(.048,120,34,1)})
  (j['Ear fin'],{r:oscillate(.035,180,47)})
  (j['Near sleeve'],{r:oscillate(.034,180,15,.017)})
  (j['Far sleeve'],{r:oscillate(-.036,180,15,-.018)})
  (j['Hem sway'],{r:oscillate(.031,180,28)})
  (j.Apron,{r:oscillate(.016,180,48)})
  (j.Underskirt,{r:oscillate(.014,180,36)})
  (j.Sash,{r:oscillate(.086,180,41)})
  (j['Hair ribbon'],{r:oscillate(.058,180,16)})
  (j['Collar bow'],{r:oscillate(.061,180,31)})
  (j['Sun fleck'],{a:ease([0,.13],[20,.94],[52,0],[205,0],[226,.95],[260,.12],[341,.02],[360,.13])});
const blink=[[0,1],[82,1],[86,.06],[90,.06],[96,1],[224,1],[229,.06],[233,.06],[239,1],[253,1],[258,.06],[261,.06],[267,1],[360,1]];
const visibility=[[0,1],[84,1],[85,0],[92,0],[94,1],[226,1],[228,0],[235,0],[237,1],[255,1],[257,0],[263,0],[265,1],[360,1]];
idle.add(j.Blink,{sy:ease(...blink)})
  (j.Open,{a:visibility})
  (j.Closed,{a:visibility.map(([f,v])=>[f,1-v])});
for(let i=0;i<2;i++) {
  idle.add(j['Iris'+i],{
    x:ease([0,0],[45,0],[55,1.4],[84,1.4],[91,0],[164,0],[173,-1.2],[226,-1.2],[231,0],[360,0]),
    y:ease([0,0],[46,0],[56,-1],[85,-1],[93,0],[165,0],[175,.75],[228,.75],[234,0],[360,0])
  })(j['Catchlight'+i],{a:oscillate(.41,120,0,.57)});
}

// Traveling displacements keep the tail continuous. Rotate the cubic handles
// by the local slope, so the contour and the stripe bend together.
const swim=timeline('Swim',180);
swim.add(j['Tail sweep'],{r:sample(180,f=>.065*cycle(f,180,10))});
for(const v of spine) {
  if (v.x < 750) continue;
  const wave=(x,f)=> {
    const u=(x-750)/255;
    return 19*u*u*cycle(f,180,57*u);
  };
  const track={vy:sample(180,f=>v.y+wave(v.x,f),10)};
  for (const side of ['in','out']) {
    if (!v[side]) continue;
    const key=side+'Angle';
    track[key]=sample(180,f=>{
      const slope=(wave(v.x+1,f)-wave(v.x-1,f))*.5;
      return v[key]+Math.atan(slope)*Math.cos(v[key])**2;
    },12);
  }
  swim.add(v.id,track);
}

const quiet=timeline('Quiet',60);
quiet.add(j.Syllable,{a:K(0),sy:K(.02),sx:K(1)})(j['Resting lips'],{a:K(1)});
const talk=timeline('Forecast',144,false);
const beats=[[0,0],[6,.86],[13,.18],[18,.67],[28,.04],[34,.94],[42,.21],[47,.55],[53,0],[58,0],[64,.9],[73,.16],[78,.58],[84,.04],[90,.98],[99,.12],[106,0],[112,.67],[117,.14],[123,.94],[133,.38],[141,0],[144,0]];
talk.add(j.Syllable,{
  sy:ease(...beats),sx:ease(...beats.map(([f,n])=>[f,.61+.44*n])),
  a:beats.map(([f,n])=>[f,Math.min(1,8*n)])
})(j['Resting lips'],{a:beats.map(([f,n])=>[f,Math.max(0,1-8*n)])});


// The reaction is a separate layer from speech: return to the current
// syllable after the smile, without restarting the forecast.
const calm=timeline('At rest',60);
const poke=timeline('Splash',92,false);
const react=(name,prop,...keys)=>{
  calm.add(j[name],{[prop]:K(keys[0][1])});
  poke.add(j[name],{[prop]:ease(...keys)});
};
react('Hop','y',[0,0],[7,4],[21,-16],[23,-16],[38,4],[48,-3],[60,0]);
react('Lean','r',[0,0],[8,-.027],[26,.095],[47,-.023],[65,.02],[89,0]);
react('Far reach','r',[0,0],[6,-.04],[24,.86],[35,.58],[46,.78],[63,.32],[74,-.025],[88,0]);
react('Near reach','r',[0,0],[7,.04],[23,-.69],[36,-.44],[47,-.56],[71,.05],[86,0]);
react('Far wrist','r',[0,0],[6,.055],[16,-.31],[28,-.18],[39,-.29],[49,-.14],[69,.09],[82,-.03],[92,0]);
react('Near wrist','r',[0,0],[6,-.03],[16,.21],[28,-.04],[38,.13],[51,.01],[69,-.085],[82,.018],[92,0]);
// The fingers uncurl a few frames behind the forearm, then relax on landing.
const spread=ease([0,0],[9,0],[26,1],[39,.12],[51,.71],[70,0],[92,0]);
for(const {vertices,offsets} of leftFingers) {
  if(vertices.length!==offsets.length) throw Error('Left hand pose does not match the outline');
  vertices.forEach(({id,x,y},i)=>{
    if(!offsets[i]) return;
    const [dx,dy]=offsets[i];
    calm.add(id,{vx:K(x),vy:K(y)});
    poke.add(id,{
      vx:spread.map(([f,t])=>[f,x+dx*t]),
      vy:spread.map(([f,t])=>[f,y+dy*t])
    });
  });
}
react('Tail flick','r',[0,0],[7,.04],[31,-.27],[45,-.035],[58,-.13],[74,.018],[91,0]);
// The apron trails the outer dress. The hem settles a little after the shoes land.
react('Skirt','sx',[0,1],[7,1.036],[16,.967],[30,1.082],[40,1.031],[52,.978],[64,1.019],[81,1]);
react('Skirt','sy',[0,1],[7,.97],[14,1.035],[29,.912],[41,1.038],[54,.976],[70,1]);
react('Underskirt','sy',[0,1],[8,.984],[17,1.024],[31,.938],[43,1.037],[56,.98],[73,1]);
react('Apron','sy',[0,1],[10,.95],[19,1.018],[32,.886],[44,1.029],[55,.965],[69,1.01],[79,1]);
react('Sash','sy',[0,1],[10,.9],[20,1.12],[33,.82],[47,1.08],[64,.97],[79,1]);
react('Far foot','r',[0,0],[9,.025],[23,.19],[36,0],[48,-.008],[60,0]);
react('Near foot','r',[0,0],[9,-.021],[24,-.106],[37,0],[52,0]);
for(const name of ['Gaze','Lips']) react(name,'a',[0,1],[6,1],[9,0],[58,0],[63,1]);
for(const name of ['Delight','Smile']) react(name,'a',[0,0],[6,0],[9,1],[58,1],[63,0]);
react('Splash','a',[0,0],[6,0],[15,1],[45,1],[76,0]);
stars.forEach(([x,y],i)=>{
  const f=6+(i*7)%14;
  const scale=ease([0,.01],[f,.01],[f+12,1.21],[f+22,.78],[f+31,1],[75,.01]);
  poke.add(j['Star'+i],{sx:scale,sy:scale,r:ease([0,-.39],[65,.44]),
    x:ease([0,x+(724-x)*.29],[44,x],[76,x+(x-724)*.08]),
    y:ease([0,y+84],[35,y+11],[76,y-28])});
});
const dry=timeline('Sunny',60);
const shower=timeline('Drizzle',120);
dry.add(j.Rain,{a:K(0)})(j.Dew,{a:K(0)});
shower.add(j.Rain,{a:K(1)})(j.Dew,{a:K(1)});
drops.forEach(([x,y],i)=>{
  const duration=i%3===0?60:40;
  const fall=f=>((f+17*i)%duration)/duration;
  shower.add(j['Rain'+i],{
    x:sample(120,f=>x-18*fall(f),2),
    y:sample(120,f=>y+108*fall(f),2),
    a:sample(120,f=>Math.max(0,Math.min(.94,fall(f)*4,(.93-fall(f))*4)),2)
  });
});
machine('Weather',{Talk:'trigger',Poke:'trigger',Rain:'bool',Sleepy:'bool',Wake:'trigger'},[
  ['Idle',idle],
  ['Tail',swim],
  ['Mouth',quiet,talk,'Talk'],
  ['Reaction',calm,poke,'Poke'],
  ['Weather',dry,shower,'Rain',200],
  ...nightLayers(j)
]);
save(new URL('./dafeiyu.riv',import.meta.url));

