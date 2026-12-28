/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later.
   KJT Fun & Games · Control Tower (Site Core 8.2.0), from KJT PilgrimWings, made deeper for the website and Bible Corner:
   - draw the way to the runway for every plane and keep them apart (eight airports, each with something new);
   - planes that want to leave: tap one when the runway is free;
   - medical flights that must land first; wind that turns, so that only one end of the runway is open; storm clouds;
   - after a shift is won, the same airport as an endless sky, with a record to beat.
   The aircraft outlines are those of KJT PilgrimWings. The airports are inspired by the real ones and are no maps of them. */
(function () {
  'use strict';
  if (!window.KJTBig) return;
  var B = window.KJTBig, T = B.T, K = window.KJTGames.kit, el = K.el, PI = Math.PI, TAU = PI * 2;
  var SHAPE = {"c172":[[-11.0,-2.9,-11.0,-1.7,-10.6,-1.3,-5.5,-0.2,-1.6,-0.2,-1.4,-0.2,-1.4,-0.0,-1.4,0.5,-0.7,6.5,-0.9,6.7,-3.1,6.9,-3.4,7.3,-3.4,8.6,-0.6,8.7,-0.2,9.0,0.2,9.0,0.6,8.7,3.4,8.6,3.4,7.3,3.1,6.9,0.9,6.7,0.7,6.5,1.4,0.5,1.4,-0.0,1.4,-0.2,1.6,-0.2,5.5,-0.2,10.6,-1.3,11.0,-1.7,11.0,-2.9,10.4,-3.5,1.4,-3.5,1.3,-3.7,1.2,-6.9,1.0,-7.6,1.2,-7.7,1.9,-7.7,1.9,-8.3,0.4,-8.3,0.3,-8.4,0.0,-9.0,-0.3,-8.4,-0.4,-8.3,-1.9,-8.3,-1.9,-7.7,-1.2,-7.7,-1.0,-7.6,-1.2,-6.9,-1.3,-3.7,-1.4,-3.5,-10.4,-3.5]],"pc12":[[-13.7,-2.0,-13.7,-1.0,-13.2,-0.7,-1.8,0.6,-1.7,0.7,-1.6,0.9,-0.8,10.0,-0.9,10.2,-1.0,10.3,-4.0,10.6,-4.4,10.9,-4.4,12.2,-0.8,12.4,-0.5,12.6,-0.2,12.7,0.2,12.7,0.5,12.6,0.8,12.4,4.4,12.2,4.4,10.9,4.0,10.6,1.0,10.3,0.9,10.2,0.8,10.0,1.6,0.9,1.7,0.7,1.8,0.6,13.2,-0.7,13.7,-1.0,13.7,-2.0,13.0,-2.4,1.8,-2.9,1.7,-3.0,1.6,-3.2,1.4,-10.3,1.2,-11.4,1.2,-11.6,1.4,-11.7,2.3,-11.7,2.3,-12.1,0.4,-12.1,0.2,-12.2,-0.0,-12.7,-0.2,-12.2,-0.4,-12.1,-2.3,-12.1,-2.3,-11.7,-1.4,-11.7,-1.2,-11.6,-1.2,-11.4,-1.4,-10.3,-1.6,-3.2,-1.7,-3.0,-1.8,-2.9,-13.0,-2.4]],"pa34":[[-12.0,-2.0,-12.0,-0.8,-11.5,-0.3,-1.4,0.5,-1.2,0.6,-1.2,0.7,-0.7,6.5,-0.8,6.6,-3.8,6.9,-4.1,7.3,-4.1,8.4,-0.6,8.7,-0.2,8.9,0.2,8.9,0.6,8.7,4.1,8.4,4.1,7.3,3.8,6.9,0.8,6.6,0.7,6.5,1.2,0.7,1.3,0.6,11.5,-0.3,12.0,-0.8,12.0,-2.0,11.4,-2.5,4.8,-2.8,4.7,-2.9,4.8,-4.0,4.6,-5.0,4.7,-5.1,5.8,-5.1,5.8,-5.7,4.2,-5.7,4.1,-5.8,3.9,-6.2,3.7,-5.8,3.5,-5.7,1.9,-5.7,1.9,-5.1,3.0,-5.1,3.2,-5.0,3.0,-4.0,3.0,-3.0,3.0,-2.9,2.8,-2.8,1.3,-2.8,1.2,-3.0,1.1,-7.8,0.8,-8.8,0.7,-8.9,-0.7,-8.9,-0.8,-8.9,-1.1,-7.8,-1.2,-3.0,-1.3,-2.8,-2.8,-2.8,-3.0,-2.9,-3.0,-3.0,-3.0,-4.0,-3.2,-5.0,-3.0,-5.1,-1.9,-5.1,-1.9,-5.7,-3.5,-5.7,-3.7,-5.8,-3.9,-6.2,-4.1,-5.8,-4.2,-5.7,-5.8,-5.7,-5.8,-5.1,-4.7,-5.1,-4.6,-5.0,-4.8,-4.0,-4.7,-2.9,-4.8,-2.7,-11.4,-2.5]],"be20":[[-11.3,-1.6,-11.3,-0.7,-4.0,0.3,-1.1,0.6,-1.0,4.3,-0.8,5.8,-0.4,7.4,-3.7,8.4,-3.7,9.3,0.0,9.4,3.7,9.3,3.7,8.4,0.4,7.4,0.8,5.8,1.0,4.3,1.1,0.6,4.0,0.3,11.3,-0.8,11.3,-1.6,10.9,-2.0,4.2,-2.4,4.1,-3.3,4.1,-4.2,4.2,-4.2,5.2,-4.2,5.2,-4.7,1.9,-4.7,1.9,-4.2,2.9,-4.2,3.0,-4.2,2.9,-2.5,2.8,-2.5,1.1,-2.6,1.0,-8.1,0.9,-8.6,0.7,-9.0,0.4,-9.3,-0.0,-9.4,-0.4,-9.3,-0.7,-9.0,-0.9,-8.6,-1.0,-8.1,-1.1,-2.6,-2.8,-2.5,-2.9,-2.5,-3.0,-4.2,-2.9,-4.2,-1.9,-4.2,-1.9,-4.7,-5.2,-4.7,-5.2,-4.2,-4.2,-4.2,-4.1,-4.2,-4.1,-3.3,-4.2,-2.4,-10.9,-2.0,-11.3,-1.6]],"a320":[[14.5,2.2,14.5,1.6,14.4,1.4,5.5,-3.3,5.7,-5.1,5.6,-6.4,4.1,-6.3,3.9,-5.4,4.0,-4.0,1.9,-5.2,1.7,-5.8,1.6,-13.0,1.3,-14.1,0.8,-15.1,0.3,-15.8,0.0,-16.0,-0.3,-15.8,-0.8,-15.1,-1.3,-14.1,-1.6,-13.0,-1.7,-5.8,-1.9,-5.2,-4.0,-4.0,-3.9,-5.4,-4.1,-6.3,-5.6,-6.4,-5.7,-5.1,-5.5,-3.3,-14.4,1.4,-14.5,1.6,-14.5,2.4,-14.5,3.1,-14.4,3.1,-14.3,2.7,-10.2,1.5,-10.0,2.1,-9.9,1.4,-7.2,0.5,-7.0,1.2,-6.8,0.4,-5.7,0.1,-5.0,0.1,-4.8,0.4,-4.7,0.1,-4.2,0.1,-4.1,0.7,-3.9,0.1,-1.7,0.1,-1.6,7.8,-1.1,11.3,-5.2,14.1,-5.3,14.3,-5.3,15.2,-5.3,15.3,-0.7,14.2,-0.2,16.0,0.2,16.0,0.7,14.2,5.3,15.3,5.3,15.1,5.3,14.3,5.2,14.1,1.1,11.3,1.6,7.8,1.7,0.1,3.9,0.1,4.1,0.7,4.2,0.1,4.7,0.1,4.8,0.4,4.9,0.1,5.7,0.1,6.8,0.4,7.0,1.2,7.2,0.5,9.9,1.4,10.0,2.1,10.2,1.5,14.3,2.7,14.4,3.1,14.5,2.2]],"b738":[[-0.2,15.2,-5.7,16.3,-5.7,15.4,-0.7,12.6,-1.2,10.1,-1.5,8.1,-1.5,0.8,-3.4,0.8,-3.5,1.6,-3.7,0.8,-4.6,0.9,-4.8,1.8,-5.0,1.0,-7.2,1.5,-7.4,2.4,-7.5,1.6,-13.5,2.9,-13.8,3.1,-13.8,3.4,-13.8,2.2,-13.8,1.9,-13.6,1.8,-4.2,-2.7,-4.3,-2.9,-4.5,-2.9,-4.6,-3.4,-4.6,-4.8,-4.5,-5.6,-3.1,-5.6,-3.0,-3.6,-1.5,-4.8,-1.5,-10.1,-1.3,-12.5,-0.7,-15.4,-0.2,-16.2,0.0,-16.3,0.2,-16.2,0.7,-15.4,1.3,-12.5,1.5,-9.8,1.6,-4.8,3.0,-3.6,3.1,-5.6,4.5,-5.6,4.6,-4.8,4.6,-3.4,4.5,-2.9,4.3,-2.9,4.2,-2.7,13.7,1.8,13.8,2.0,13.8,2.4,13.8,3.4,13.8,3.1,13.5,2.9,7.5,1.6,7.4,2.4,7.2,1.5,5.0,1.0,4.8,1.8,4.6,0.9,3.7,0.8,3.5,1.6,3.4,0.8,1.5,0.8,1.5,8.1,1.2,10.1,0.7,12.6,5.7,15.4,5.7,16.3,0.2,15.2,0.0,15.7,-0.2,15.2]],"e190":[[-12.3,1.4,-12.6,1.5,-12.6,3.2,-12.4,3.3,-12.3,3.2,-12.3,2.6,-12.2,2.5,-4.5,0.9,-1.5,0.7,-1.3,0.8,-1.3,6.9,-1.1,9.2,-0.7,11.8,-0.8,12.0,-5.2,14.8,-5.2,16.2,-5.2,16.2,-0.4,14.7,-0.2,14.9,-0.1,15.6,0.2,15.5,0.2,14.9,0.4,14.7,5.2,16.2,5.2,16.2,5.2,14.8,0.8,12.0,0.7,11.8,1.1,9.4,1.3,7.1,1.3,0.9,1.4,0.7,4.5,0.9,12.2,2.5,12.3,2.7,12.3,3.3,12.6,3.3,12.6,3.2,12.6,1.5,12.3,1.4,12.0,0.9,4.9,-2.5,4.8,-2.7,4.9,-3.5,4.8,-4.8,4.5,-4.8,4.1,-4.9,3.7,-4.8,3.4,-4.8,3.3,-3.6,3.1,-3.4,1.3,-4.3,1.3,-14.0,1.1,-14.9,0.8,-15.6,0.5,-16.0,0.0,-16.2,-0.5,-16.0,-0.8,-15.6,-1.1,-14.9,-1.3,-14.0,-1.3,-4.3,-3.1,-3.4,-3.3,-3.6,-3.4,-4.8,-3.7,-4.8,-4.1,-4.9,-4.5,-4.8,-4.8,-4.8,-4.9,-3.5,-4.8,-2.6,-4.9,-2.5,-12.0,0.9,-12.3,1.4]],"a321":[[-1.4,10.6,-1.0,12.6,-1.1,13.0,-4.8,15.6,-4.8,16.5,-0.7,15.5,-0.2,17.2,0.2,17.2,0.7,15.5,4.8,16.5,4.9,15.6,1.0,12.9,1.4,10.6,1.6,9.4,1.6,0.6,3.6,0.6,3.8,1.2,3.9,0.6,4.3,0.6,4.4,0.9,4.5,0.6,5.2,0.6,6.3,0.9,6.4,1.6,6.6,1.0,9.1,1.8,9.2,2.4,9.4,1.9,13.2,3.0,13.2,3.4,13.3,3.2,13.3,2.0,13.2,1.8,5.0,-2.5,5.2,-4.2,5.1,-5.3,3.7,-5.3,3.6,-4.4,3.7,-3.1,1.7,-4.3,1.6,-4.5,1.5,-14.4,1.2,-15.4,0.7,-16.4,0.3,-17.0,-0.0,-17.2,-0.3,-17.0,-0.8,-16.4,-1.2,-15.4,-1.5,-14.4,-1.6,-4.5,-1.7,-4.3,-3.7,-3.1,-3.6,-4.4,-3.7,-5.3,-5.1,-5.3,-5.2,-4.2,-5.0,-2.5,-12.9,1.6,-13.2,1.9,-13.3,2.1,-13.2,3.4,-13.2,3.0,-9.4,1.9,-9.2,2.4,-9.1,1.8,-6.6,1.0,-6.4,1.6,-6.3,0.9,-5.2,0.6,-4.5,0.6,-4.4,0.9,-4.3,0.6,-3.9,0.6,-3.8,1.2,-3.6,0.6,-1.6,0.6,-1.4,10.6]],"a359":[[-1.7,-14.9,-1.8,-7.1,-2.0,-6.6,-5.2,-4.0,-5.1,-5.7,-5.3,-6.9,-6.2,-7.0,-7.3,-6.9,-7.5,-5.8,-7.5,-4.3,-7.3,-3.4,-6.8,-3.1,-6.8,-2.9,-18.9,5.7,-19.6,6.7,-19.7,7.8,-19.7,8.0,-19.4,7.1,-18.4,6.5,-10.5,3.3,-10.4,3.7,-10.2,3.1,-7.8,2.2,-7.7,2.7,-7.5,2.1,-6.2,1.7,-4.9,1.6,-4.7,2.1,-4.5,1.5,-2.0,1.5,-1.8,3.8,-1.7,10.4,-1.5,12.1,-0.9,14.9,-1.1,15.3,-5.2,18.5,-5.5,19.1,-5.8,20.4,-0.4,18.4,-0.1,19.4,0.0,20.2,0.1,19.4,0.5,18.4,5.9,20.4,5.6,19.1,5.2,18.5,1.1,15.3,1.0,14.9,1.6,12.1,1.8,10.4,1.8,3.8,2.1,1.5,4.6,1.5,4.8,2.1,4.9,1.6,6.2,1.7,7.5,2.1,7.7,2.7,7.9,2.2,10.2,3.1,10.4,3.7,10.6,3.3,18.5,6.5,19.4,7.1,19.7,8.0,19.7,6.8,19.4,6.3,18.9,5.7,6.8,-2.9,6.8,-3.1,7.3,-3.4,7.5,-4.3,7.6,-5.8,7.3,-6.9,6.2,-7.0,5.4,-6.9,5.2,-5.7,5.3,-4.0,2.8,-5.9,2.0,-6.8,1.8,-7.1,1.8,-13.3,1.7,-15.8,1.2,-18.0,0.8,-19.4,0.3,-20.2,0.0,-20.4,-0.5,-19.9,-1.0,-18.7,-1.5,-16.5,-1.7,-14.9]],"b77w":[[-18.6,7.1,-18.6,7.5,-18.5,7.5,-6.7,1.9,-2.1,0.8,-1.8,0.9,-1.8,1.1,-1.8,7.8,-1.7,9.7,-1.4,12.7,-0.9,16.1,-1.0,16.3,-6.1,20.3,-6.2,21.8,-6.1,21.9,-0.6,19.5,-0.4,19.5,-0.3,19.7,-0.2,21.0,0.2,21.0,0.3,19.7,0.4,19.5,0.6,19.5,6.0,21.9,6.1,21.9,6.1,20.3,1.0,16.3,0.9,16.1,1.4,12.7,1.7,9.7,1.8,7.8,1.8,1.1,1.9,0.9,2.1,0.8,6.7,1.9,18.5,7.5,18.6,7.4,18.6,7.1,17.9,4.6,6.7,-3.0,6.6,-3.2,6.7,-3.8,6.7,-4.4,6.6,-5.3,6.5,-6.0,6.1,-6.1,5.6,-6.3,5.1,-6.1,4.6,-6.1,4.6,-5.3,4.5,-4.8,4.4,-4.7,4.2,-4.7,1.8,-6.3,1.7,-18.9,1.5,-20.1,1.1,-21.0,0.7,-21.6,0.0,-21.9,-0.7,-21.6,-1.1,-21.0,-1.5,-20.1,-1.7,-18.9,-1.8,-6.3,-4.2,-4.7,-4.4,-4.7,-4.5,-4.8,-4.6,-5.3,-4.6,-6.1,-5.1,-6.1,-5.6,-6.3,-6.1,-6.1,-6.5,-6.0,-6.6,-5.3,-6.7,-4.4,-6.7,-3.8,-6.6,-3.2,-6.7,-3.0,-17.9,4.6,-18.6,7.1]],"b789":[[-18.8,7.0,-18.7,7.1,-6.8,1.3,-2.1,0.2,-1.9,0.3,-1.8,0.4,-1.8,6.9,-1.8,8.6,-1.5,11.4,-0.9,14.8,-1.0,14.9,-6.2,19.1,-6.3,20.8,-6.2,20.9,-0.5,18.3,-0.3,18.4,-0.2,19.2,0.2,19.2,0.3,18.4,0.4,18.3,0.6,18.3,6.2,20.9,6.3,20.8,6.2,19.1,1.0,14.9,0.9,14.8,1.5,11.4,1.8,8.6,1.8,6.9,1.8,0.4,2.0,0.2,2.1,0.2,6.8,1.3,18.7,7.1,18.8,7.0,18.2,5.0,7.2,-2.7,7.2,-2.9,7.3,-3.5,7.3,-4.1,7.2,-4.9,7.1,-5.6,6.7,-5.6,6.2,-5.8,5.7,-5.6,5.3,-5.6,5.1,-4.6,5.0,-4.4,4.8,-4.4,1.9,-6.5,1.8,-18.0,1.6,-19.2,1.2,-20.0,0.7,-20.6,0.0,-20.9,-0.7,-20.6,-1.2,-20.0,-1.6,-19.2,-1.8,-18.0,-1.9,-6.5,-4.8,-4.4,-5.0,-4.4,-5.1,-4.6,-5.3,-5.6,-5.7,-5.6,-6.2,-5.8,-6.7,-5.6,-7.1,-5.6,-7.2,-4.9,-7.3,-4.1,-7.3,-3.5,-7.2,-2.9,-7.2,-2.7,-18.2,5.0,-18.8,7.0]],"a380":[[-1.9,12.1,-1.6,11.7,-1.4,11.2,-1.8,8.4,-1.9,2.7,-2.2,-0.3,-4.6,0.4,-4.8,1.0,-5.0,0.4,-7.0,1.2,-7.1,1.9,-7.3,1.8,-7.4,1.4,-9.2,2.1,-9.2,2.8,-9.4,3.0,-9.5,2.2,-11.6,3.1,-11.8,4.1,-11.9,3.2,-13.6,4.0,-13.8,4.9,-14.0,4.1,-21.6,7.4,-21.9,8.2,-21.9,7.6,-21.8,6.2,-21.3,5.0,-14.2,-0.3,-14.5,-2.3,-14.5,-3.6,-14.3,-3.9,-12.4,-3.8,-12.2,-3.3,-12.3,-1.6,-8.5,-4.6,-8.7,-5.6,-8.8,-6.9,-8.7,-7.7,-8.5,-8.2,-6.9,-8.2,-6.8,-8.1,-6.7,-7.3,-6.8,-5.9,-3.6,-8.4,-2.0,-9.9,-1.9,-10.2,-1.9,-15.4,-1.5,-17.9,-1.0,-19.4,-0.6,-19.9,-0.0,-20.2,0.3,-20.1,0.7,-19.6,1.2,-18.4,1.4,-17.4,1.8,-14.5,1.8,-10.2,2.0,-9.8,3.3,-8.5,6.7,-5.9,6.7,-7.4,6.9,-7.9,7.1,-8.0,8.4,-8.0,8.6,-7.6,8.7,-6.9,8.4,-4.3,12.5,-1.5,12.4,-2.9,12.6,-3.7,14.4,-3.7,14.6,-3.2,14.6,-1.9,14.2,-0.2,21.0,4.9,21.6,6.1,21.9,8.2,21.9,8.2,21.5,7.4,14.0,4.0,13.9,4.7,13.8,4.9,13.7,4.0,11.7,3.2,11.7,4.0,11.6,4.1,11.4,3.1,9.5,2.2,9.3,3.2,9.2,3.0,9.1,2.1,7.4,1.4,7.2,1.7,7.0,1.8,6.8,1.2,5.1,0.5,5.0,1.0,4.7,1.1,4.5,0.5,2.1,-0.2,2.0,1.7,1.8,2.7,1.7,8.3,1.3,11.5,1.5,11.8,7.8,16.9,8.3,17.9,8.7,19.6,0.5,16.4,0.3,19.1,-0.0,20.2,-0.3,19.1,-0.5,16.5,-8.8,19.6,-8.0,16.8,-1.9,12.1]],"ec35":[[-9.8,-15.0,-3.0,-8.3,-3.0,-8.1,-3.0,-5.6,-2.9,-4.3,-3.0,-4.1,-9.8,2.7,-8.8,3.6,-2.9,-2.4,-2.7,-2.4,-2.5,-2.3,-1.8,-1.1,-1.3,-0.5,-0.9,-0.2,-0.8,-0.0,-0.5,10.0,-0.5,10.2,-0.7,10.3,-2.6,10.3,-2.6,11.4,-0.7,11.4,-0.5,11.6,-0.4,11.8,-0.3,13.8,-0.3,15.9,0.6,15.9,0.6,11.6,0.7,11.5,0.9,11.4,2.6,11.4,2.6,10.3,0.8,10.3,0.6,10.3,0.5,10.1,0.8,0.0,0.8,-0.2,1.4,-0.5,1.8,-1.1,2.5,-2.3,2.6,-2.4,2.8,-2.4,8.8,3.6,9.8,2.7,3.0,-4.1,2.9,-4.3,3.0,-5.6,3.0,-8.1,3.0,-8.3,9.8,-15.0,8.8,-15.9,3.1,-10.2,2.9,-10.1,2.6,-10.2,2.2,-11.3,2.1,-11.4,-2.1,-11.4,-2.2,-11.3,-2.6,-10.2,-2.8,-10.1,-3.0,-10.1,-8.8,-15.9]],"h225":[[-11.5,1.4,-10.8,2.4,-3.2,-2.7,-2.9,-2.8,-2.7,-2.6,-2.3,-0.8,-1.7,0.5,-1.3,1.2,-0.8,1.5,-0.7,1.7,-0.4,13.0,-0.5,13.2,-0.7,13.3,-2.5,13.4,-2.5,14.2,-0.7,14.2,-0.4,14.3,-0.4,14.5,-0.4,18.4,0.6,18.4,0.6,14.4,0.7,14.2,0.9,14.2,2.5,14.2,2.5,13.4,0.8,13.3,0.7,13.2,0.4,12.8,0.7,1.7,0.8,1.6,0.9,1.4,1.2,1.4,1.4,1.6,3.1,7.5,4.3,7.2,2.1,-0.4,2.6,-2.2,2.9,-4.7,3.0,-4.8,3.2,-4.8,13.4,-4.5,13.4,-5.7,3.2,-6.1,2.9,-6.2,2.8,-6.4,2.7,-8.9,2.5,-10.5,5.2,-18.0,4.0,-18.4,1.6,-11.8,1.3,-11.7,-2.0,-11.7,-2.5,-10.3,-2.7,-9.1,-2.8,-8.9,-2.9,-8.8,-3.2,-8.9,-10.2,-14.3,-10.9,-13.3,-2.9,-7.0,-2.8,-6.8,-2.8,-4.6,-3.0,-4.3]]};
  var CRAFT = { small: [33, 25, ['c172', 'pc12', 'pa34', 'be20']], jet: [46, 35, ['a320', 'b738', 'e190', 'a321']], heavy: [62, 31, ['a359', 'b77w', 'b789', 'a380']], heli: [34, 23, ['ec35', 'h225']] };
  var KINDS = ['small', 'jet', 'heavy', 'heli'], LIVERY = ['#1F5FA8', '#B3382C', '#1E7A4C', '#D9962B', '#243B55', '#2B8C99'];
  /* strips: [ax, ay, bx, by, small]; a round place for helicopters: [x, y]. Field 420 × 780.
     goal, seconds between planes (first, last), how often each kind comes, and what is new there */
  var FIELDS = [
    { id: 'BEY', name: 'Beirut', ground: 'sea', strips: [[150, 520, 250, 260]], term: [282, 360, 40, 130], goal: 6, slow: 11, fast: 7, mix: [0, 1, 0, 0] },
    { id: 'ATH', name: 'Athens', ground: 'green', strips: [[125, 540, 125, 250], [305, 520, 305, 360, 1]], term: [192, 330, 46, 150], goal: 9, slow: 9, fast: 5.5, mix: [2, 3, 0, 0], medic: 1 },
    { id: 'CAI', name: 'Cairo', ground: 'desert', strips: [[90, 330, 330, 270], [90, 470, 330, 530]], term: [140, 378, 140, 42], goal: 12, slow: 9, fast: 5.4, mix: [0, 3, 2, 0], medic: 1, leave: 3 },
    { id: 'YUL', name: 'Montreal', ground: 'snow', strips: [[110, 560, 230, 260], [310, 520, 345, 380, 1]], term: [232, 420, 44, 130], goal: 13, slow: 9, fast: 5.2, mix: [3, 3, 1, 0], medic: 1, leave: 3, wind: 1 },
    { id: 'SYD', name: 'Sydney', ground: 'sea', strips: [[190, 540, 160, 250], [325, 250]], term: [240, 350, 44, 140], goal: 14, slow: 8.4, fast: 5, mix: [0, 3, 1, 2], medic: 1, leave: 3 },
    { id: 'LHR', name: 'London', ground: 'green', strips: [[75, 290, 345, 290], [345, 500, 75, 500]], term: [120, 372, 180, 46], goal: 18, slow: 7.4, fast: 4.3, mix: [0, 4, 3, 0], rain: 1, medic: 2, leave: 5, wind: 1 },
    { id: 'KEF', name: 'Reykjavik', ground: 'snow', strips: [[130, 540, 130, 260], [300, 330, 345, 480, 1], [300, 590]], term: [196, 350, 44, 130], goal: 18, slow: 7.4, fast: 4.4, mix: [3, 3, 1, 2], night: 1, aurora: 1, medic: 2, leave: 4 },
    { id: 'JFK', name: 'New York', ground: 'sea', strips: [[80, 300, 330, 240], [330, 560, 90, 510], [345, 400]], term: [130, 372, 150, 48], goal: 22, slow: 7, fast: 4, mix: [0, 4, 3, 2], night: 1, storms: 2, medic: 2, leave: 5, wind: 1 }];
  var HINT = ['Touch a plane and draw its way to one end of the runway.', 'Small planes may use the short runway. Large ones need the long one.', 'A plane at the runway wants to leave. Tap it when the runway is free.', 'The wind blows. Land only at the end with the green arrows.', 'Helicopters land on the round H.', 'Two planes must never come too close.', 'Night shift: watch the lights.', 'Planes lose their way in the storm clouds. Lead them around.'];

  function rng(s) { return function () { s |= 0; s = s + 0x6D2B79F5 | 0; var t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
  function hyp(a, b) { return Math.hypot(a, b); }
  function dist(a, b) { return Math.hypot(a.x - b.x, a.y - b.y); }
  function clamp(v, a, b) { return v < a ? a : v > b ? b : v; }
  function turn(from, to, most) { var d = (to - from) % TAU; if (d > PI) d -= TAU; if (d < -PI) d += TAU; return from + clamp(d, -most, most); }
  function strip(s) { var pad = s.length < 4, a = { x: s[0], y: s[1] }, b = pad ? a : { x: s[2], y: s[3] }; return { a: a, b: b, pad: pad, small: !!s[4], len: dist(a, b), dir: Math.atan2(b.y - a.y, b.x - a.x), busy: 0 }; }
  function field(f, wide) {
    var o = Object.assign({}, f), t = f.term;
    o.strips = f.strips.map(function (s) { return strip(!wide ? s : s.length < 4 ? [s[1], s[0]] : [s[1], s[0], s[3], s[2], s[4]]); });
    o.t = wide ? { x: t[1], y: t[0], w: t[3], h: t[2] } : { x: t[0], y: t[1], w: t[2], h: t[3] }; o.wide = wide; return o;
  }
  function takes(s, kind) { return s.pad ? kind === 'heli' : kind !== 'heli' && (!s.small || kind === 'small'); }
  var PATH = {};
  function shape(n) {
    if (PATH[n]) return PATH[n]; var p = new Path2D(), x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9;
    SHAPE[n].forEach(function (q) { for (var i = 0; i < q.length; i += 2) { p[i ? 'lineTo' : 'moveTo'](q[i], q[i + 1]); x0 = Math.min(x0, q[i]); x1 = Math.max(x1, q[i]); y0 = Math.min(y0, q[i + 1]); y1 = Math.max(y1, q[i + 1]); } p.closePath(); });
    return PATH[n] = { p: p, x0: x0, x1: x1, y0: y0, y1: y1, w: x1 - x0, h: y1 - y0, long: Math.max(x1 - x0, y1 - y0), cx: (x0 + x1) / 2 };
  }

  /* ================= the ground, drawn once ================= */
  function ground(c, f, V, still) {
    var r = rng(f.id.charCodeAt(0) * 961 + f.id.charCodeAt(1) * 31 + f.id.charCodeAt(2)), late = [], cars = [], P = { green: ['#7FA65A', '#93B86B', '#6B934C'], sea: ['#92AB66', '#A5BC78', '#7D9856'], desert: ['#D9BC86', '#E6CC9A', '#C9A970'], snow: ['#E3EAEE', '#F6F9FB', '#CBD7DF'] }[f.ground], t = f.t, tcx = t.x + t.w / 2, tcy = t.y + t.h / 2;
    function rr(x, y, w, h, q) { c.beginPath(); if (c.roundRect) c.roundRect(x, y, w, h, q); else c.rect(x, y, w, h); }
    function disc(x, y, q, col) { c.fillStyle = col; c.beginPath(); c.arc(x, y, q, 0, TAU); c.fill(); }
    function near(p, d) {
      if (p.x > t.x - d && p.x < t.x + t.w + d && p.y > t.y - d && p.y < t.y + t.h + d) return true;
      return f.strips.some(function (s) { var ux = s.b.x - s.a.x, uy = s.b.y - s.a.y, k = s.pad ? 0 : clamp(((p.x - s.a.x) * ux + (p.y - s.a.y) * uy) / (s.len * s.len), 0, 1); return hyp(p.x - s.a.x - ux * k, p.y - s.a.y - uy * k) < d; });
    }
    function tree(x, y, s) {
      var q = f.ground === 'snow' ? ['#4F6F64', '#DCE8EA'] : f.ground === 'desert' ? ['#6F8A4A', '#8FA85F'] : ['#3F6B3A', '#5F8F4B'];
      disc(x + s * .55, y + s * .7, s, 'rgba(10,20,20,.24)'); disc(x, y, s, q[0]); disc(x - s * .25, y - s * .3, s * .6, q[1]); disc(x - s * .4, y - s * .45, s * .26, 'rgba(255,255,255,.22)');
    }
    c.save(); c.fillStyle = P[0]; c.fillRect(V.x, V.y, V.w, V.h);
    var i, x, y, k;
    if (f.ground === 'green' || f.ground === 'sea') {
      for (y = Math.floor(V.y / 88); y * 88 < V.y + V.h; y++) for (x = Math.floor(V.x / 88); x * 88 < V.x + V.w; x++) {
        var qx = x * 88 + r() * 10, qy = y * 88 + r() * 10, qw = 80 - r() * 24, qh = 80 - r() * 24; c.globalAlpha = .55; c.fillStyle = [P[1], P[2], '#B9BE6E', '#86A860', '#C7BE7C'][r() * 5 | 0]; rr(qx, qy, qw, qh, 6); c.fill();
        c.globalAlpha = .2; c.strokeStyle = P[2]; c.lineWidth = 1; var up = r() < .5; c.beginPath(); for (k = 5; k < (up ? qw : qh); k += 5) { if (up) { c.moveTo(qx + k, qy); c.lineTo(qx + k, qy + qh); } else { c.moveTo(qx, qy + k); c.lineTo(qx + qw, qy + k); } } c.stroke(); c.globalAlpha = 1;
      }
    } else for (i = 0; i < 150; i++) { c.save(); c.translate(V.x + V.w * r(), V.y + V.h * r()); c.rotate(-.35 + r() * .3); var dw = 40 + r() * 90; c.globalAlpha = .3; c.fillStyle = i % 2 ? P[1] : P[2]; c.beginPath(); c.ellipse(0, 0, dw / 2, dw * .14, 0, 0, TAU); c.fill(); c.globalAlpha = .5; c.strokeStyle = P[1]; c.lineWidth = 1.2; c.beginPath(); c.ellipse(0, 0, dw / 2, dw * .14, 0, PI, TAU); c.stroke(); c.restore(); }
    /* a soft light from the upper left */
    var sun = c.createLinearGradient(V.x, V.y, V.x + V.w, V.y + V.h); sun.addColorStop(0, 'rgba(255,248,214,.22)'); sun.addColorStop(1, 'rgba(20,40,70,.16)'); c.fillStyle = sun; c.fillRect(V.x, V.y, V.w, V.h);
    /* a country road with cars */
    if (!still) {
      var tall = V.h >= V.w, far = tall ? V.x + V.w - 26 : V.y + V.h - 26; c.lineCap = 'butt';
      [[13, 'rgba(0,0,0,.12)'], [10, f.ground === 'snow' ? '#A9B4BB' : '#A8A296'], [1, 'rgba(255,255,255,.75)']].forEach(function (q, n) { c.lineWidth = q[0]; c.strokeStyle = q[1]; c.setLineDash(n === 2 ? [7, 8] : []); c.beginPath(); if (tall) { c.moveTo(far, V.y); c.lineTo(far, V.y + V.h); } else { c.moveTo(V.x, far); c.lineTo(V.x + V.w, far); } c.stroke(); }); c.setLineDash([]);
      for (i = 0; i < 7; i++) cars.push({ tall: tall, far: far + (i % 2 ? 2.7 : -2.7), at: r(), v: (i % 2 ? 1 : -1) * (.018 + r() * .02), col: ['#fff', '#C0392B', '#2E6F9E', '#E0B13A', '#44505A'][i % 5] });
    }
    for (i = 0; i < (f.ground === 'desert' ? 26 : 190); i++) { x = V.x + V.w * r(); y = V.y + V.h * r(); if (!near({ x: x, y: y }, 48)) tree(x, y, 3.2 + r() * 3.6); }
    /* the sea on the left, or above on a wide screen */
    if (f.ground === 'sea') {
      var tl = V.h >= V.w, len = tl ? V.h : V.w, fr = tl ? V.y : V.x, sea = new Path2D(); sea.moveTo(tl ? V.x - 40 : fr, tl ? fr : V.y - 40);
      for (k = 0; k <= 60; k++) { var q = fr + len * k / 60, w = 62 + 17 * Math.sin(q / 61 + f.goal) + 8 * Math.sin(q / 23) + 3 * Math.sin(q / 9); sea.lineTo(tl ? w : q, tl ? q : w); } sea.lineTo(tl ? V.x - 40 : fr + len, tl ? fr + len : V.y - 40); sea.closePath();
      c.lineJoin = 'round'; c.lineWidth = 22; c.strokeStyle = 'rgba(214,196,146,.7)'; c.stroke(sea); c.lineWidth = 15; c.strokeStyle = '#EFDDAE'; c.stroke(sea);
      var sg = tl ? c.createLinearGradient(V.x, 0, 82, 0) : c.createLinearGradient(0, V.y, 0, 82); sg.addColorStop(0, '#175C80'); sg.addColorStop(.7, '#2F8CAB'); sg.addColorStop(1, '#55B9C4'); c.fillStyle = sg; c.fill(sea);
      c.save(); c.clip(sea); [[26, .12], [16, .18], [8, .28], [3, .7]].forEach(function (z) { c.lineWidth = z[0]; c.strokeStyle = 'rgba(224,248,244,' + z[1] + ')'; c.stroke(sea); }); c.restore(); f.sea = sea;
    }
    town(); port(); c.restore(); return { late: late, cars: cars };

    function town() {
      var roofs = ['#C98B6B', '#B9735A', '#D9C2A0', '#A9A49C', '#E2D8C6'], road = f.ground === 'snow' ? '#C3CDD4' : f.ground === 'desert' ? '#CDB58A' : '#D9D3C5';
      var spots = [[V.x + V.w * .82, V.y + V.h * .1], [V.x + V.w * .86, V.y + V.h * .9]]; if (f.ground !== 'sea') spots.push([V.x + V.w * .14, V.y + V.h * .9]);
      spots.forEach(function (o) {
        var a = -.45 + r() * .9, co = Math.cos(a), si = Math.sin(a), cells = [], x, y;
        for (y = -4; y <= 4; y++) for (x = -4; x <= 4; x++) { var d = hyp(x, y), px = x * 25, py = y * 25; if (d > 2.3 + r() * 2 || near({ x: o[0] + px * co - py * si, y: o[1] + px * si + py * co }, 66)) continue; cells.push([px, py, d]); }
        c.save(); c.translate(o[0], o[1]); c.rotate(a); c.fillStyle = road; cells.forEach(function (q) { rr(q[0] - 14, q[1] - 14, 28, 28, 4); c.fill(); });
        cells.forEach(function (q) {
          var park = r() < .11, big = q[2] < 1.6 && r() < .5, n = big ? 1 : 2; c.fillStyle = f.ground === 'snow' ? '#EDF2F5' : f.ground === 'desert' ? '#DDC596' : park ? '#A9BF86' : '#BDC4A2'; rr(q[0] - 10.5, q[1] - 10.5, 21, 21, 3); c.fill();
          if (park) { for (var j = 0; j < 4; j++) tree(q[0] - 5 + 10 * (j % 2), q[1] - 5 + 10 * (j >> 1), 3.4); return; }
          for (j = 0; j < n * n; j++) {
            if (!big && r() < .2) continue; var w = big ? 13 + r() * 5 : 6 + r() * 2.4, h = big ? 11 + r() * 6 : 6 + r() * 2.4, mx = q[0] + (big ? 0 : -5 + 10 * (j % 2)), my = q[1] + (big ? 0 : -5 + 10 * (j >> 1));
            c.fillStyle = 'rgba(0,0,0,.26)'; c.fillRect(mx - w / 2 + (big ? 3.4 : 1.7), my - h / 2 + (big ? 4 : 2), w, h); c.fillStyle = f.ground === 'snow' ? '#F0EEEC' : roofs[r() * 5 | 0]; c.fillRect(mx - w / 2, my - h / 2, w, h); c.fillStyle = 'rgba(255,255,255,.17)'; c.fillRect(mx - w / 2, my - h / 2, w, h / 2);
            if (f.night && r() < .66) late.push([o[0] + mx * co - my * si, o[1] + mx * si + my * co, big ? 9 : 5, '255,213,138']);
          }
        }); c.restore();
      });
    }
    function port() {
      c.lineCap = 'round'; c.globalAlpha = .9; c.strokeStyle = c.fillStyle = P[1]; c.lineWidth = 76;
      f.strips.forEach(function (s) { c.beginPath(); if (s.pad) { c.arc(s.a.x, s.a.y, 35, 0, TAU); c.fill(); } else { c.moveTo(s.a.x, s.a.y); c.lineTo(s.b.x, s.b.y); c.stroke(); } }); rr(t.x - 48, t.y - 48, t.w + 96, t.h + 96, 34); c.fill(); c.globalAlpha = 1;
      var con = f.ground === 'snow' ? '#AEB8BE' : '#B9B6AC', ways = [];
      f.strips.forEach(function (s) { if (!s.pad) [.06, .5, .94].forEach(function (k) { var p = { x: s.a.x + (s.b.x - s.a.x) * k, y: s.a.y + (s.b.y - s.a.y) * k }; ways.push([p, apron(f, p)]); }); });
      function lines(w, col) { c.lineWidth = w; c.strokeStyle = col; ways.forEach(function (q) { c.beginPath(); c.moveTo(q[0].x, q[0].y); c.lineTo(q[1].x, q[1].y); c.stroke(); }); }
      lines(15, 'rgba(0,0,0,.1)'); lines(13, con); c.fillStyle = con; rr(t.x - 27, t.y - 27, t.w + 54, t.h + 54, 9); c.fill();
      c.fillStyle = 'rgba(0,0,0,.05)'; for (var i = 0; i < 26; i++) { rr(t.x - 24 + r() * (t.w + 40), t.y - 24 + r() * (t.h + 40), 10, 10, 1); c.fill(); }
      lines(1.1, '#E5B93C'); c.lineWidth = 1.1; c.strokeStyle = '#E5B93C'; rr(t.x - 23, t.y - 23, t.w + 46, t.h + 46, 7); c.stroke();
      f.strips.forEach(function (s) { s.pad ? pad(s) : run(s); }); terminal();
      if (f.night) { c.fillStyle = 'rgba(8,16,44,.68)'; c.fillRect(V.x, V.y, V.w, V.h); c.globalCompositeOperation = 'lighter'; late.forEach(function (q) { var g = c.createRadialGradient(q[0], q[1], 0, q[0], q[1], q[2]); g.addColorStop(0, 'rgba(' + q[3] + ',.8)'); g.addColorStop(1, 'rgba(' + q[3] + ',0)'); c.fillStyle = g; c.fillRect(q[0] - q[2], q[1] - q[2], q[2] * 2, q[2] * 2); }); c.globalCompositeOperation = 'source-over'; }
    }
    function run(s) {
      var w = s.small ? 17 : 25, l = s.len; c.save(); c.translate(s.a.x, s.a.y); c.rotate(s.dir); c.fillStyle = '#8D8B85'; rr(-10, -w / 2 - 2, l + 20, w + 4, 2); c.fill(); c.fillStyle = f.ground === 'snow' ? '#626A70' : '#4B4E52'; c.fillRect(-9, -w / 2, l + 18, w);
      var sh = c.createLinearGradient(0, -w / 2, 0, w / 2); sh.addColorStop(0, 'rgba(255,255,255,.09)'); sh.addColorStop(1, 'rgba(0,0,0,.12)'); c.fillStyle = sh; c.fillRect(-9, -w / 2, l + 18, w);
      for (var i = 0; i < 26; i++) { c.fillStyle = 'rgba(0,0,0,' + (.05 + r() * .12) + ')'; c.fillRect((i % 2 ? .1 : .74) * l + r() * l * .16, -w * .22 + r() * w * .44, 12 + r() * 22, 1.1); }
      c.fillStyle = 'rgba(255,255,255,.95)';
      for (var e = 0; e < 2; e++) { c.save(); if (e) { c.translate(l, 0); c.rotate(PI); } var n = s.small ? 4 : 6; for (i = 0; i < n; i++) c.fillRect(-4, -w / 2 + 2.4 + (w - 4.8) * (i + .5) / n - (w - 4.8) / n * .27, 14, (w - 4.8) / n * .55); if (!s.small) { c.fillRect(l * .17 - 6, -6.5, 12, 3); c.fillRect(l * .17 - 6, 3.5, 12, 3); } c.restore(); }
      for (var x = 24; x < l - 26; x += 17) c.fillRect(x, -.8, 9, 1.6); c.restore();
      var ux = Math.cos(s.dir), uy = Math.sin(s.dir), vx = -uy * (w / 2 + 1.5), vy = ux * (w / 2 + 1.5);
      if (f.night) { for (x = -6; x <= l + 6; x += 13) [1, -1].forEach(function (k) { late.push([s.a.x + ux * x + vx * k, s.a.y + uy * x + vy * k, 6, '255,240,194']); }); [[s.a, -9], [s.b, 9]].forEach(function (q) { for (var k = -1; k <= 1; k++) late.push([q[0].x + ux * q[1] + vx * k * .7, q[0].y + uy * q[1] + vy * k * .7, 8, '108,240,143']); }); }
    }
    function pad(s) {
      disc(s.a.x, s.a.y, 23, '#8D8B85'); disc(s.a.x, s.a.y, 21, '#55595E'); c.strokeStyle = 'rgba(255,255,255,.95)'; c.lineWidth = 2.2; c.beginPath(); c.arc(s.a.x, s.a.y, 17, 0, TAU); c.moveTo(s.a.x - 5, s.a.y - 8); c.lineTo(s.a.x - 5, s.a.y + 8); c.moveTo(s.a.x + 5, s.a.y - 8); c.lineTo(s.a.x + 5, s.a.y + 8); c.moveTo(s.a.x - 5, s.a.y); c.lineTo(s.a.x + 5, s.a.y); c.stroke();
      if (f.night) for (var i = 0; i < 12; i++) late.push([s.a.x + Math.cos(i * PI / 6) * 22, s.a.y + Math.sin(i * PI / 6) * 22, 6, '155,232,255']);
    }
    function terminal() {
      var wide = t.w > t.h, snow = f.ground === 'snow', k; c.fillStyle = 'rgba(0,0,0,.3)'; rr(t.x + 6, t.y + 8, t.w, t.h, 8); c.fill();
      /* bridges to the gates */
      c.fillStyle = '#D7DADA'; for (k = 14; k < (wide ? t.w : t.h) - 8; k += 26) { if (wide) { c.fillRect(t.x + k, t.y - 9, 4, 10); c.fillRect(t.x + k, t.y + t.h - 1, 4, 10); } else { c.fillRect(t.x - 9, t.y + k, 10, 4); c.fillRect(t.x + t.w - 1, t.y + k, 10, 4); } }
      var g = wide ? c.createLinearGradient(0, t.y, 0, t.y + t.h) : c.createLinearGradient(t.x, 0, t.x + t.w, 0); g.addColorStop(0, snow ? '#fff' : '#F6F3EC'); g.addColorStop(1, snow ? '#C3D1DA' : '#B8C0C4'); c.fillStyle = g; rr(t.x, t.y, t.w, t.h, 8); c.fill();
      c.strokeStyle = 'rgba(64,80,96,.2)'; c.lineWidth = 1.2; c.beginPath(); for (k = 9; k < (wide ? t.w : t.h) - 4; k += 9) { if (wide) { c.moveTo(t.x + k, t.y + 1); c.lineTo(t.x + k, t.y + t.h - 1); } else { c.moveTo(t.x + 1, t.y + k); c.lineTo(t.x + t.w - 1, t.y + k); } } c.stroke();
      c.fillStyle = '#6FB3CC'; if (wide) rr(t.x + 8, tcy - 3.4, t.w - 16, 6.8, 3); else rr(tcx - 3.4, t.y + 8, 6.8, t.h - 16, 3); c.fill(); c.fillStyle = 'rgba(255,255,255,.45)'; if (wide) c.fillRect(t.x + 10, tcy - 2.6, t.w - 20, 1.6); else c.fillRect(tcx - 2.6, t.y + 10, 1.6, t.h - 20);
      var q = wide ? [t.x + t.w - 15, t.y + 11] : [t.x + t.w - 11, t.y + 15]; disc(q[0] + 7, q[1] + 10, 9.5, 'rgba(0,0,0,.32)'); disc(q[0], q[1], 9.5, '#E9ECEC'); disc(q[0], q[1], 7.4, '#2E6F8C'); disc(q[0] - 2, q[1] - 2, 3.2, 'rgba(255,255,255,.35)'); disc(q[0], q[1], 4.2, '#F7F7F2');
      if (f.night) { for (k = 10; k < (wide ? t.w : t.h); k += 14) late.push([wide ? t.x + k : tcx, wide ? tcy : t.y + k, 14, '255,223,160']); late.push([q[0], q[1], 16, '155,232,255']); }
    }
  }
  /* where the taxiway from p reaches the apron, and a gate there */
  function apron(f, p) { var t = f.t; return { x: clamp(p.x, t.x - 24, t.x + t.w + 24), y: clamp(p.y, t.y - 24, t.y + t.h + 24) }; }
  function gate(f, m) { var t = f.t, p = apron(f, m), k = .15 + .7 * ((m.look * 3 + m.col) % 7) / 6; return t.w > t.h ? { x: t.x - 15 + (t.w + 30) * k, y: p.y < t.y + t.h / 2 ? t.y - 15 : t.y + t.h + 15 } : { x: p.x < t.x + t.w / 2 ? t.x - 15 : t.x + t.w + 15, y: t.y - 15 + (t.h + 30) * k }; }

  /* ================= one plane ================= */
  function plane(c, m, night) {
    var s = shape(CRAFT[m.kind][2][m.look]), size = CRAFT[m.kind][0], h = m.high, k = size / s.long * (.86 + .14 * h), a = m.shown, ux = Math.cos(m.nose), uy = Math.sin(m.nose);
    function at(x, y, fn) { c.save(); c.translate(x, y); c.rotate(m.nose + PI / 2); c.scale(k * (1 - .1 * Math.abs(m.bank || 0)), k); fn(); c.restore(); }
    c.globalAlpha = (.34 - .1 * h) * a; at(m.x + 14 * h + 1.5, m.y + 20 * h + 2, function () { c.fillStyle = '#081018'; c.fill(s.p); });
    c.globalAlpha = a;
    if (m.trail && m.trail.length > 2 && m.kind !== 'small' && m.kind !== 'heli') { c.lineCap = 'round'; for (var i = 1; i < m.trail.length; i++) { c.globalAlpha = a * .22 * i / m.trail.length * h; c.strokeStyle = '#fff'; c.lineWidth = 5.5 - 3 * i / m.trail.length; c.beginPath(); c.moveTo(m.trail[i - 1].x, m.trail[i - 1].y); c.lineTo(m.trail[i].x, m.trail[i].y); c.stroke(); } c.globalAlpha = a; }
    at(m.x, m.y, function () {
      c.lineJoin = 'round'; c.lineWidth = 2.4 / k; c.strokeStyle = 'rgba(28,40,50,.75)'; c.stroke(s.p); var g = c.createLinearGradient(s.x0, 0, s.x1, 0); g.addColorStop(0, '#fff'); g.addColorStop(.47, '#F3F5F6'); g.addColorStop(.53, '#DCE2E6'); g.addColorStop(1, '#B9C4CC'); c.fillStyle = g; c.fill(s.p);
      c.save(); c.clip(s.p); c.fillStyle = m.medic ? '#D6362B' : LIVERY[m.col];
      if (m.kind === 'small' || m.kind === 'heli') c.fillRect(s.cx - s.w * .06, s.y0, s.w * .12, s.h); else { c.fillRect(s.x0, s.y1 - s.h * .2, s.w, s.h * .2); c.fillRect(s.x0, s.y0, s.w * .05, s.h); c.fillRect(s.x1 - s.w * .05, s.y0, s.w * .05, s.h); c.fillStyle = 'rgba(30,60,80,.75)'; c.fillRect(s.cx - s.w * .03, s.y0 + s.h * .035, s.w * .06, s.h * .025); }
      c.restore();
      if (m.kind === 'heli') { var hy = s.y0 + s.h * .36, l = s.h * .52; c.fillStyle = 'rgba(255,255,255,.17)'; c.beginPath(); c.arc(s.cx, hy, l, 0, TAU); c.fill(); c.strokeStyle = 'rgba(29,38,45,.8)'; c.lineWidth = 1.8 / k; for (var i = 0; i < 4; i++) { var b = m.age * 19 + i * PI / 2; c.beginPath(); c.moveTo(s.cx, hy); c.lineTo(s.cx + Math.cos(b) * l, hy + Math.sin(b) * l); c.stroke(); } }
    });
    if (m.medic) { c.fillStyle = '#fff'; c.beginPath(); c.arc(m.x, m.y, 7, 0, TAU); c.fill(); c.fillStyle = '#D6362B'; c.fillRect(m.x - 1.7, m.y - 5, 3.4, 10); c.fillRect(m.x - 5, m.y - 1.7, 10, 3.4); }
    function lamp(x, y, col, q) { var g = c.createRadialGradient(x, y, 0, x, y, q); g.addColorStop(0, 'rgba(' + col + ',' + a + ')'); g.addColorStop(1, 'rgba(' + col + ',0)'); c.fillStyle = g; c.fillRect(x - q, y - q, q * 2, q * 2); }
    if (night) {
      if (h > 0 || m.state === 'take') { c.save(); c.globalCompositeOperation = 'lighter'; var bx = m.x + ux * size * .5, by = m.y + uy * size * .5, g = c.createRadialGradient(bx, by, 2, bx, by, 80); g.addColorStop(0, 'rgba(255,244,205,.34)'); g.addColorStop(1, 'rgba(255,244,205,0)'); c.fillStyle = g; c.beginPath(); c.moveTo(bx, by); c.arc(bx, by, 80, m.nose - .28, m.nose + .28); c.fill(); c.restore(); }
      lamp(m.x - uy * size * .44, m.y + ux * size * .44, '85,255,136', 6); lamp(m.x + uy * size * .44, m.y - ux * size * .44, '255,90,74', 6); lamp(m.x + ux * size * .5, m.y + uy * size * .5, '255,243,201', 13);
    }
    if ((m.age * 1.4) % 1 < .14 && h > 0) lamp(m.x - ux * size * .42, m.y - uy * size * .42, '255,255,255', night ? 10 : 7);
    c.globalAlpha = 1;
  }

  /* ================= one shift ================= */
  function shift(F, n, endless, done) {
    var S = F.S, base = FIELDS[n], G = { name: T(base.name), back: T('All airports'), canFast: true, help: T('Land every plane, and keep them apart.') }, f, V, scale = 1, pic = null, look, fingers = {}, R = Math.random;
    var planes, coming, puffs, storms, near, time, next, landed, left, scares, met, streak, best, wind, windT, turned, medics, sentOut, clouds = [], shake = 0, glints = [];
    G.about = function () { return (endless ? T('Endless sky') + ' · ' : '') + T('{0} of {1} are safe', landed, endless ? '∞' : base.goal); };
    G.again = function () { return shift(F, n, endless, done); };
    function reset() { planes = []; coming = []; puffs = []; storms = []; near = {}; time = 0; next = 1; landed = left = scares = streak = best = 0; met = null; wind = 0; windT = 0; turned = false; medics = 0; sentOut = 0; fingers = {}; for (var i = 0; i < (base.storms || 0); i++) storms.push({ x: V.x + V.w * (.2 + .6 * R()), y: V.y + V.h * (i + .3) / base.storms }); }
    G.size = function (w, h, d) {
      var wide = w > h, W = wide ? 780 : 420, H = wide ? 420 : 780, had = f && f.wide === wide; scale = Math.min(w / W, h / H); V = { w: w / scale, h: h / scale }; V.x = W / 2 - V.w / 2; V.y = H / 2 - V.h / 2; f = field(base, wide);
      pic = document.createElement('canvas'); pic.width = Math.round(w * d); pic.height = Math.round(h * d); var c = pic.getContext('2d'); c.scale(scale * d, scale * d); c.translate(-V.x, -V.y); look = ground(c, f, V);
      clouds = [0, 1, 2, 3].map(function (i) { return { x: V.x + V.w * (i / 4), y: V.y + V.h * (.12 + .25 * i), r: 46 + i * 9, v: 5 + i * 1.7 }; }); glints = []; for (var i = 0; i < 70; i++) glints.push([R(), R(), R() * 6]);
      if (!had) reset();
    };
    G.start = function () { F.say(T(HINT[n]), 8); S.music([196, 220, 247, 294, 330, 392], 1150, .022); };
    G.end = function () {};
    function field2(p) { return { x: p[0] / scale + V.x, y: p[1] / scale + V.y }; }
    /* the open end of a strip when the wind blows: 0 both, 1 land from a to b, -1 from b to a */
    function openEnd(s) { if (!f.wind || s.pad) return 0; var x = Math.cos(s.dir), y = Math.sin(s.dir), d = Math.abs(x) > Math.abs(y) ? Math.sign(x) : Math.sign(y); return (wind % 2 ? -1 : 1) * d; }

    function call() {
      var sum = f.mix.reduce(function (a, b) { return a + b; }, 0), k = R() * sum | 0, i = 0; while (k >= f.mix[i]) k -= f.mix[i++]; var kind = KINDS[i], at = null, room = -1;
      for (i = 0; i < 7; i++) {
        var e = R() * 4 | 0, t = .15 + .7 * R(), p = [{ x: V.x + V.w * t, y: V.y }, { x: V.x + V.w, y: V.y + V.h * t }, { x: V.x + V.w * t, y: V.y + V.h }, { x: V.x, y: V.y + V.h * t }][e], d = 1e9;
        planes.concat(coming).forEach(function (m) { if (m.state === 'air') d = Math.min(d, dist(m, p)); }); if (d > room) { room = d; at = p; }
      }
      var c = Math.atan2(V.y + V.h / 2 + (R() - .5) * V.h * .5 - at.y, V.x + V.w / 2 + (R() - .5) * V.w * .5 - at.x), m = mover(kind, at, c); m.wait = 2.4;
      if (f.medic && medics < f.medic * (endless ? 9 : 1) && landed >= 3 && !planes.some(function (x) { return x.medic; }) && R() < .3 && kind !== 'heavy') { m.medic = 46; m.full = 46; medics++; S.play('medic'); F.say(T('A medical flight! Bring it down before the others.'), 4); } else S.play('radio', .4);
      coming.push(m);
    }
    function mover(kind, p, c) { return { kind: kind, look: R() * CRAFT[kind][2].length | 0, col: R() * 6 | 0, x: p.x, y: p.y, course: c, nose: c, state: 'air', way: [], to: null, fromB: false, high: 1, along: 0, shown: 1, age: R() * 3, bank: 0, trail: [], tr: 0 }; }
    /* a plane that wants to leave waits beside the runway */
    function wish() {
      var list = f.strips.filter(function (s) { return !s.pad && !s.small && !planes.some(function (m) { return m.at === s; }); }); if (!list.length) return; var s = list[R() * list.length | 0], o = openEnd(s), b = o ? o < 0 : R() < .5, a = b ? s.b : s.a, p = apron(f, { x: a.x + (s.b.x - s.a.x) * (b ? -.06 : .06), y: a.y + (s.b.y - s.a.y) * (b ? -.06 : .06) }), g;
      var m = mover(R() < .3 && f.mix[2] ? 'heavy' : 'jet', p, 0), hx = a.x + (p.x - a.x), hy = a.y + (p.y - a.y), l = hyp(p.x - a.x, p.y - a.y) || 1; g = gate(f, m); m.x = g.x; m.y = g.y; m.state = 'out'; m.high = 0; m.shown = 0; m.at = s; m.fromB = b; m.hold = { x: a.x + (hx - a.x) / l * 34, y: a.y + (hy - a.y) / l * 34 }; m.way = [p, m.hold]; m.nose = m.course = Math.atan2(p.y - m.y, p.x - m.x); planes.push(m);
    }
    function busy(s) { return planes.some(function (m) { return m.to === s && (m.state === 'land' && m.along < s.len * .82 || m.state === 'air' && rest(m) < 78) || m.at === s && (m.state === 'line' || m.state === 'take'); }); }
    function rest(m) { var l = 0, p = m; m.way.forEach(function (q) { l += dist(p, q); p = q; }); return l; }
    function safe(m) { landed++; streak++; best = Math.max(best, streak); if (m.medic) { S.play('good'); F.say(T('Well done! The sick will be helped in time.'), 3); m.medic = 0; m.saved = 1; } else if (streak % 5 === 0) { S.play('good'); F.say(T('{0} safe in a row!', streak), 2); } }

    G.step = function (dt) { var k = Math.max(1, Math.ceil(dt / .03)); for (var i = 0; i < k && !G.over; i++) step(dt / k); hear(); };
    function step(dt) {
      time += dt; next -= dt; shake = Math.max(0, shake - dt); var goal = endless ? 1e9 : f.goal, up = planes.filter(function (m) { return m.state === 'air'; }).length + coming.length, k = clamp(landed / (endless ? 40 : f.goal), 0, 1);
      if (next <= 0 || !up && next > 2.5) { if (landed + up < goal + 3 && up < 9) call(); next = (f.slow + (f.fast - f.slow) * k) * (.85 + .3 * R()); }
      if (f.leave && time > 12 + sentOut * (endless ? 26 : 22) && (endless || sentOut < f.leave)) { sentOut++; wish(); }
      if (f.wind && !turned && (endless ? time > windT + 60 : landed >= f.goal / 2)) { windT = time; turned = !endless; wind++; S.play('wind'); F.say(T('The wind turns! Use the other end of the runway.'), 5); planes.forEach(function (m) { if (m.state === 'air' && m.to && !m.to.pad && rest(m) > 60) { m.way = []; m.to = null; } if (m.state === 'out' || m.state === 'hold') { var b = openEnd(m.at) < 0; if (b !== m.fromB) { m.fromB = b; var a = b ? m.at.b : m.at.a, p = apron(f, a), l = dist(p, a) || 1; m.hold = { x: a.x + (p.x - a.x) / l * 34, y: a.y + (p.y - a.y) / l * 34 }; m.way = [apron(f, m), p, m.hold]; m.state = 'out'; } } }); }
      coming = coming.filter(function (m) { m.wait -= dt; if (m.wait > 0) return true; planes.push(m); return false; });
      storms.forEach(function (s, i) { s.x += 7 * dt; s.y += (i % 2 ? -3 : 3) * dt; if (s.x > V.x + V.w + 60) { s.x = V.x - 60; s.y = V.y + V.h * (.2 + .6 * R()); } });
      clouds.forEach(function (q) { q.x += q.v * dt; if (q.x > V.x + V.w + 130) q.x = V.x - 130; });
      puffs = puffs.filter(function (p) { p.t += dt; return p.t < p.life; });
      planes.forEach(function (m) { m.age += dt; ({ air: fly, land: land, taxi: roll, out: out, hold: function () {}, line: line, take: take })[m.state](m, dt); });
      planes = planes.filter(function (m) { return m.state !== 'gone'; });
      watch(); if (landed + left >= goal && !G.over) finish(true);
    }
    function fly(m, dt) {
      var sp = CRAFT[m.kind][1], go = sp * dt, c0 = m.nose; if (!m.inside && m.x > V.x + 12 && m.x < V.x + V.w - 12 && m.y > V.y + 12 && m.y < V.y + V.h - 12) m.inside = true;
      if (m.medic) { m.medic -= dt; if (m.medic <= 0) { m.medic = 0; scares++; streak = 0; S.play('sad'); F.say(T('The medical flight waited too long.'), 3); } }
      storms.forEach(function (s) { if (m.way.length && dist(m, s) < 36) { m.way = []; m.to = null; } });
      while (go > 0 && m.way.length) { var q = m.way[0], d = dist(m, q); if (d > .01) m.course = Math.atan2(q.y - m.y, q.x - m.x); if (d > go) { m.x += (q.x - m.x) / d * go; m.y += (q.y - m.y) / d * go; go = 0; } else { m.x = q.x; m.y = q.y; m.way.shift(); go -= d; } }
      if (!m.way.length && m.to) {
        var s = m.to; if (!s.pad && planes.some(function (x) { return x !== m && x.at === s && (x.state === 'line' || x.state === 'take' && x.high < .2); })) { /* the runway is not free: once around */ m.to = null; scares++; streak = 0; S.play('alarm', .9); F.say(T('The runway was not free. It flies around again.'), 3); return; }
        m.state = 'land'; if (!s.pad) m.course = s.dir + (m.fromB ? PI : 0); return;
      }
      if (go > 0) {
        if (m.inside && (m.x < V.x + 26 || m.x > V.x + V.w - 26 || m.y < V.y + 26 || m.y > V.y + V.h - 26)) m.course = turn(m.course, Math.atan2(V.y + V.h / 2 - m.y, V.x + V.w / 2 - m.x), 1.5 * dt);
        m.x += Math.cos(m.course) * go; m.y += Math.sin(m.course) * go; if (m.inside) { m.x = clamp(m.x, V.x + 4, V.x + V.w - 4); m.y = clamp(m.y, V.y + 4, V.y + V.h - 4); }
      }
      var l = m.to ? rest(m) : 1e9; m.high = l > 130 ? 1 : .32 + .68 * l / 130; m.nose = turn(m.nose, m.course, 4 * dt); m.bank += (clamp((m.nose - c0) / dt * .8, -1, 1) - m.bank) * Math.min(1, 6 * dt);
      m.tr -= dt; if (m.tr <= 0) { m.tr = .16; m.trail.push({ x: m.x - Math.cos(m.nose) * CRAFT[m.kind][0] * .3, y: m.y - Math.sin(m.nose) * CRAFT[m.kind][0] * .3 }); if (m.trail.length > 16) m.trail.shift(); }
    }
    function smoke(m) { [1, -1].forEach(function (k) { puffs.push({ x: m.x - Math.sin(m.course) * CRAFT[m.kind][0] * .1 * k, y: m.y + Math.cos(m.course) * CRAFT[m.kind][0] * .1 * k, t: 0, life: 1.2, r: 13 }); }); }
    function land(m, dt) {
      var s = m.to, was = m.high; m.nose = turn(m.nose, m.course, 5 * dt); m.bank *= .9; m.trail.shift();
      if (s.pad) { m.high = Math.max(0, m.high - dt * .4); if (was > 0 && !m.high) { safe(m); S.play('tyre', .2); } if (!m.high) { m.along += dt; if (m.along > 1.6) m.shown = Math.max(0, m.shown - dt); if (!m.shown) m.state = 'gone'; } return; }
      var a = m.fromB ? s.b : s.a, b = m.fromB ? s.a : s.b, k = m.along / s.len; m.along += CRAFT[m.kind][1] * 1.25 * (k < .2 ? 1 : Math.max(.28, 1 - (k - .2) * 1.45)) * dt; k = m.along / s.len; m.x = a.x + (b.x - a.x) * k; m.y = a.y + (b.y - a.y) * k; m.high = Math.max(0, .32 * (1 - k / .17));
      if (was > 0 && !m.high) { safe(m); S.play('tyre', .2); smoke(m); if (f.rain) for (var i = 0; i < 6; i++) puffs.push({ x: m.x + (R() - .5) * 16, y: m.y + (R() - .5) * 16, t: 0, life: .9, r: 8 }); }
      if (k > .8) { m.state = 'taxi'; var p = apron(f, m); m.way = [p, gate(f, m)]; }
    }
    function drive(m, v, dt) { var go = v * dt; while (go > 0 && m.way.length) { var q = m.way[0], d = dist(m, q); if (d > .01) m.course = Math.atan2(q.y - m.y, q.x - m.x); if (d > go) { m.x += (q.x - m.x) / d * go; m.y += (q.y - m.y) / d * go; go = 0; } else { m.x = q.x; m.y = q.y; m.way.shift(); go -= d; } } m.nose = turn(m.nose, m.course, 2.8 * dt); }
    function roll(m, dt) { drive(m, 17, dt); if (m.way.length < 2 && (!m.way.length || dist(m, m.way[0]) < 14)) m.shown = Math.max(0, m.shown - dt * .9); if (!m.shown) m.state = 'gone'; }
    function out(m, dt) { m.shown = Math.min(1, m.shown + dt); drive(m, 20, dt); if (!m.way.length) { m.state = 'hold'; m.since = time; S.play('radio', .4); if (left + sentOut < 3) F.say(T('A plane at the runway wants to leave. Tap it when the runway is free.'), 6); } }
    function line(m, dt) { drive(m, 26, dt); if (!m.way.length) { m.course = m.at.dir + (m.fromB ? PI : 0); if (Math.abs(((m.nose - m.course) % TAU + TAU + PI) % TAU - PI) < .06) { m.state = 'take'; m.v = 6; m.along = 0; S.play('roar'); } } }
    function take(m, dt) { m.nose = turn(m.nose, m.course, 3 * dt); m.v = Math.min(78, m.v + 24 * dt); m.along += m.v * dt; m.x += Math.cos(m.course) * m.v * dt; m.y += Math.sin(m.course) * m.v * dt; if (m.along > m.at.len * .55) m.high = Math.min(1, m.high + dt * .5); m.free = m.high < .5; if (m.x < V.x - 50 || m.x > V.x + V.w + 50 || m.y < V.y - 50 || m.y > V.y + V.h + 50) { m.state = 'gone'; left++; streak++; } }
    function watch() {
      var l = planes.filter(function (m) { m.warn = false; return m.state === 'air' && m.inside; }), now = {};
      for (var i = 0; i < l.length; i++) for (var j = i + 1; j < l.length; j++) {
        var d = dist(l[i], l[j]), r = (CRAFT[l[i].kind][0] + CRAFT[l[j].kind][0]) * .33; if (!l[i].id) l[i].id = R(); if (!l[j].id) l[j].id = R(); if (d < r) { met = [l[i], l[j]]; finish(false); return; }
        if (d > r + 26) continue; var key = l[i].id + '|' + l[j].id; now[key] = 1; l[i].warn = l[j].warn = true; if (!near[key]) { scares++; streak = 0; S.play('alarm', .9); shake = .25; }
      } near = now;
    }
    function hear() { if (G.over) return; var a = planes.filter(function (m) { return m.state === 'air' && m.kind !== 'heli'; }).length, h = planes.some(function (m) { return m.kind === 'heli' && m.high > 0; }); S.loop('jet', Math.min(1, .2 + a * .13)); S.loop('rotor', h ? 1 : 0); S.loop('rain', f.rain || f.storms ? .8 : 0); S.loop('wind', f.storms || f.ground === 'snow' ? .5 : f.wind ? .3 : 0); if (f.storms && R() < .0012) S.play('thunder', 5); }
    function finish(won) { G.over = true; G.t = 0; S.quiet(); S.still(); won ? S.play('win') : S.play('alarm'); setTimeout(function () { if (F.game() === G) done(n, endless, won, { landed: landed + left, goal: f.goal, scares: scares, best: best }); }, won ? 700 : 1300); }

    /* fingers */
    G.down = function (q, id) {
      var p = field2(q), best = null, d = Math.max(34, 34 / scale); planes.forEach(function (m) { if (m.state !== 'air' && m.state !== 'hold') return; var x = dist(m, p); if (x < d) { d = x; best = m; } }); if (!best) return;
      if (best.state === 'hold') { if (busy(best.at)) { S.play('alarm', .5); F.say(T('Wait: the runway is not free yet.'), 2); } else { var a = best.fromB ? best.at.b : best.at.a; best.way = [{ x: a.x, y: a.y }]; best.state = 'line'; S.play('fix'); } return; }
      best.way = []; best.to = null; fingers[id] = best; S.play('tick');
    };
    G.move = function (q, id) { var m = fingers[id]; if (!m || m.state !== 'air') return; var p = field2(q), a = m.way.length ? m.way[m.way.length - 1] : m, k = Math.ceil(dist(a, p) / 14), x = a.x, y = a.y; for (var i = 1; i <= k; i++) if (trace(m, { x: x + (p.x - x) * i / k, y: y + (p.y - y) * i / k })) { delete fingers[id]; if (m.to) S.play('fix'); break; } };
    G.up = function (id) { delete fingers[id]; };
    function trace(m, p) {
      if (m.to) return true; var a = m.way.length ? m.way[m.way.length - 1] : m; if (dist(a, p) < 5) return false;
      for (var i = 0; i < f.strips.length; i++) { var s = f.strips[i]; if (!takes(s, m.kind)) continue; var o = openEnd(s); for (var b = 0; b < (s.pad ? 1 : 2); b++) { if (o && (o < 0) !== !!b) continue; var e = b ? s.b : s.a, z = b ? s.a : s.b; if (dist(p, e) > 25) continue; if (!s.pad && ((z.x - e.x) * (p.x - a.x) + (z.y - e.y) * (p.y - a.y)) / s.len / dist(p, a) < -.2) continue; m.way.push({ x: e.x, y: e.y }); m.to = s; m.fromB = !!b; return true; } }
      m.way.push(p); return false;
    }
    /* plays by itself: for the tests */
    G.helper = function () {
      var free = new Map(); planes.forEach(function (m) { if (m.to && m.state === 'air') free.set(m.to, Math.max(free.get(m.to) || 0, rest(m) / CRAFT[m.kind][1])); });
      planes.forEach(function (m) { if (m.state === 'hold' && !busy(m.at) && !(free.get(m.at) < 9)) { var a = m.fromB ? m.at.b : m.at.a; m.way = [{ x: a.x, y: a.y }]; m.state = 'line'; free.set(m.at, 9); } if (m.state !== 'air' || m.to || !m.inside) return; var b0 = null; f.strips.forEach(function (s) { if (!takes(s, m.kind)) return; var o = openEnd(s); for (var b = 0; b < (s.pad ? 1 : 2); b++) { if (o && (o < 0) !== !!b) continue; if (planes.some(function (x) { return x.at === s && (x.state === 'line' || x.state === 'take' && x.high < .2); })) continue; var a = b ? s.b : s.a, e = b ? s.a : s.b, w = s.pad ? a : { x: a.x - (e.x - a.x) / s.len * 62, y: a.y - (e.y - a.y) / s.len * 62 }, t = (dist(m, w) + dist(w, a)) / CRAFT[m.kind][1]; if (t < (free.has(s) ? free.get(s) : -9) + 4.5) continue; if (!b0 || t < b0[0]) b0 = [t, s, !!b, s.pad ? [w] : [w, { x: a.x, y: a.y }]]; } }); if (b0) { m.way = b0[3]; m.to = b0[1]; m.fromB = b0[2]; free.set(b0[1], b0[0]); } });
    };
    G.state = function () { return { landed: landed, left: left, scares: scares, time: time, over: G.over, met: !!met, planes: planes.length, wind: wind }; };

    /* ---- drawing ---- */
    function cloud(c, x, y, r, seed, col, a) { for (var i = 0; i < 7; i++) { var q = i * 2.4 + seed, px = x + Math.cos(q) * r * .62, py = y + Math.sin(q) * r * .34, s = r * (.62 + .2 * Math.sin(i * 1.7 + seed)), g = c.createRadialGradient(px, py, s * .15, px, py, s); g.addColorStop(0, 'rgba(' + col + ',' + a + ')'); g.addColorStop(1, 'rgba(' + col + ',0)'); c.fillStyle = g; c.beginPath(); c.arc(px, py, s, 0, TAU); c.fill(); } }
    G.draw = function (c) {
      c.save(); c.setTransform(1, 0, 0, 1, 0, 0); c.drawImage(pic, 0, 0); c.restore(); c.save(); if (shake > 0) c.translate(Math.sin(time * 90) * 3 * shake * 4, Math.cos(time * 77) * 2 * shake * 4); c.scale(scale, scale); c.translate(-V.x, -V.y); var t = time, i;
      if (f.sea) { c.save(); c.clip(f.sea); c.strokeStyle = 'rgba(255,255,255,.55)'; c.lineWidth = 1.2; c.lineCap = 'round'; glints.forEach(function (q) { var a = Math.sin(t * 1.3 + q[2]); if (a < .1) return; c.globalAlpha = a * (f.night ? .25 : .6); var x = f.wide ? V.x + q[0] * V.w : V.x + q[0] * (90 - V.x), y = f.wide ? V.y + q[1] * (90 - V.y) : V.y + q[1] * V.h; c.beginPath(); c.moveTo(x, y); c.quadraticCurveTo(x + 4, y - 2, x + 8, y); c.stroke(); }); c.globalAlpha = 1; c.restore(); }
      look.cars.forEach(function (q) { var p = (((q.at + q.v * t * .5) % 1) + 1) % 1; c.fillStyle = q.col; if (q.tall) c.fillRect(q.far - 1.6, V.y + p * V.h, 3.2, 6); else c.fillRect(V.x + p * V.w, q.far - 1.6, 6, 3.2); if (f.night) { c.fillStyle = 'rgba(255,240,190,.8)'; if (q.tall) c.fillRect(q.far - 1.4, V.y + p * V.h + (q.v > 0 ? 6 : -1.5), 2.8, 1.5); else c.fillRect(V.x + p * V.w + (q.v > 0 ? 6 : -1.5), q.far - 1.4, 1.5, 2.8); } });
      /* the open end when the wind blows: green arrows; the closed one: a red line */
      if (f.wind) f.strips.forEach(function (s) { var o = openEnd(s); if (!o) return; var a = o < 0 ? s.b : s.a, z = o < 0 ? s.a : s.b, d = s.dir + (o < 0 ? PI : 0), w = (s.small ? 17 : 25) / 2; c.save(); c.translate(a.x, a.y); c.rotate(d); c.strokeStyle = '#6CF08F'; c.lineWidth = 3; c.lineJoin = c.lineCap = 'round'; for (var k = 0; k < 3; k++) { c.globalAlpha = .35 + .6 * Math.max(0, Math.sin(t * 5 - k * -1.1)); c.beginPath(); c.moveTo(-22 - k * 10 - 5, -6); c.lineTo(-22 - k * 10, 0); c.lineTo(-22 - k * 10 - 5, 6); c.stroke(); } c.restore(); c.save(); c.translate(z.x, z.y); c.rotate(d); c.globalAlpha = .85; c.strokeStyle = '#F0604D'; c.lineWidth = 3; c.beginPath(); c.moveTo(12, -w); c.lineTo(12, w); c.stroke(); c.restore(); });
      Object.keys(fingers).forEach(function (id) { var m = fingers[id]; c.strokeStyle = '#7CF0A6'; c.lineWidth = 3; c.globalAlpha = .5 + .35 * Math.sin(t * 6); f.strips.forEach(function (s) { if (!takes(s, m.kind)) return; var o = openEnd(s); (s.pad ? [s.a] : o ? [o < 0 ? s.b : s.a] : [s.a, s.b]).forEach(function (e) { c.beginPath(); c.arc(e.x, e.y, s.pad ? 27 : 22, 0, TAU); c.stroke(); }); }); c.globalAlpha = 1; });
      planes.forEach(function (m) { if (!m.way.length || m.state !== 'air') return; var held = Object.keys(fingers).some(function (k) { return fingers[k] === m; }); c.lineJoin = c.lineCap = 'round'; function go() { c.beginPath(); c.moveTo(m.x, m.y); m.way.forEach(function (q) { c.lineTo(q.x, q.y); }); c.stroke(); } c.strokeStyle = 'rgba(16,24,32,.32)'; c.lineWidth = 5; go(); c.strokeStyle = m.to ? '#8CF5B0' : held ? '#fff' : '#FFE9A8'; c.lineWidth = 2.6; c.setLineDash([6, 6]); c.lineDashOffset = -t * 16; go(); c.setLineDash([]); });
      puffs.forEach(function (p) { var k = p.t / p.life, r = 3 + p.r * k, g = c.createRadialGradient(p.x, p.y, 0, p.x, p.y, r); g.addColorStop(0, 'rgba(255,255,255,' + .6 * (1 - k) + ')'); g.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = g; c.beginPath(); c.arc(p.x, p.y, r, 0, TAU); c.fill(); });
      planes.slice().sort(function (a, b) { return a.high - b.high; }).forEach(function (m) {
        var z = CRAFT[m.kind][0]; if (m.warn) { c.globalAlpha = .5 + .4 * Math.sin(t * 11); c.strokeStyle = '#FF6A3D'; c.lineWidth = 2.6; c.fillStyle = 'rgba(255,106,61,.25)'; c.beginPath(); c.arc(m.x, m.y, z * .72, 0, TAU); c.fill(); c.stroke(); c.globalAlpha = 1; }
        if (m.state === 'hold') { var r = (t * .8) % 1; c.strokeStyle = 'rgba(255,210,77,' + (1 - r) + ')'; c.lineWidth = 3; c.beginPath(); c.arc(m.x, m.y, z * .5 + 16 * r, 0, TAU); c.stroke(); }
        if (m.medic) { var k = m.medic / m.full; c.lineWidth = 4; c.strokeStyle = 'rgba(255,255,255,.35)'; c.beginPath(); c.arc(m.x, m.y, z * .68, 0, TAU); c.stroke(); c.strokeStyle = k > .35 ? '#7CF0A6' : '#FF6A3D'; c.beginPath(); c.arc(m.x, m.y, z * .68, -PI / 2, -PI / 2 + TAU * k); c.stroke(); }
        plane(c, m, f.night);
      });
      if (met) { c.strokeStyle = '#FF6A3D'; c.lineWidth = 4; c.beginPath(); c.arc((met[0].x + met[1].x) / 2, (met[0].y + met[1].y) / 2, 48, 0, TAU); c.stroke(); }
      storms.forEach(function (s, i) { cloud(c, s.x + 10, s.y + 18, 44, i, '10,16,30', .35); cloud(c, s.x, s.y, 48, i, '58,68,83', .95); if ((t + i * 2.3) % 5 < .13) cloud(c, s.x, s.y, 32, i + 3, '244,240,200', .85); });
      if (!f.night) clouds.forEach(function (q, i) { cloud(c, q.x + 34, q.y + 50, q.r, i, '20,40,50', .07); cloud(c, q.x, q.y, q.r, i, '255,255,255', f.rain ? .26 : .17); });
      if (f.aurora) { c.save(); c.globalCompositeOperation = 'lighter'; for (i = 0; i < 3; i++) { var yy = V.y + V.h * (.1 + .13 * i), g = c.createLinearGradient(0, yy - 50, 0, yy + 60); g.addColorStop(0, 'rgba(60,220,150,0)'); g.addColorStop(.5, i % 2 ? 'rgba(90,140,235,.13)' : 'rgba(70,235,160,.15)'); g.addColorStop(1, 'rgba(60,220,150,0)'); c.fillStyle = g; c.beginPath(); c.moveTo(V.x, yy); for (var x = 0; x <= 20; x++) c.lineTo(V.x + V.w * x / 20, yy - 40 + Math.sin(x * .7 + t * .4 + i) * 22); for (x = 20; x >= 0; x--) c.lineTo(V.x + V.w * x / 20, yy + 50 + Math.sin(x * .6 + t * .33 + i) * 22); c.fill(); } c.restore(); }
      if (f.rain || f.storms) { c.strokeStyle = 'rgba(210,228,244,.32)'; c.lineWidth = 1; c.beginPath(); for (i = 0; i < 90; i++) { var rx = V.x + ((i * 97.3 + t * 90) % V.w), ry = V.y + ((i * 53.7 + t * 620) % V.h); c.moveTo(rx, ry); c.lineTo(rx + 2.4, ry + 13); } c.stroke(); }
      if (f.ground === 'snow') { c.fillStyle = 'rgba(255,255,255,.85)'; for (i = 0; i < 70; i++) { var sx = V.x + (((i * 71.9 + Math.sin(t * .7 + i) * 16 + t * 9) % V.w) + V.w) % V.w, sy = V.y + ((i * 41.3 + t * (22 + i % 5 * 7)) % V.h); c.beginPath(); c.arc(sx, sy, 1 + i % 3 * .5, 0, TAU); c.fill(); } }
      coming.forEach(function (m) { var a = .55 + .45 * Math.sin(m.wait * 9), ux = Math.cos(m.course), uy = Math.sin(m.course), px = clamp(m.x + ux * 20, V.x + 14, V.x + V.w - 14), py = clamp(m.y + uy * 20, V.y + 14, V.y + V.h - 14); c.globalAlpha = a; c.fillStyle = m.medic ? '#FF5A4A' : '#FFD24D'; c.beginPath(); c.moveTo(px + ux * 13, py + uy * 13); c.lineTo(px - ux * 8 - uy * 11, py - uy * 8 + ux * 11); c.lineTo(px - ux * 3, py - uy * 3); c.lineTo(px - ux * 8 + uy * 11, py - uy * 8 - ux * 11); c.fill(); c.globalAlpha = 1; });
      c.restore();
      /* how many are safe: small, in the corner opposite the button */
      c.save(); c.font = '700 17px system-ui,sans-serif'; c.textBaseline = 'middle'; var rtl = /^(ar|ur|fa)$/.test(K.lang), tx = (landed + left) + (endless ? '' : ' / ' + f.goal), wx = c.measureText(tx).width + 22; c.globalAlpha = .72; c.fillStyle = 'rgba(16,28,40,.5)'; c.beginPath(); if (c.roundRect) c.roundRect(rtl ? G.w - wx - 12 : 12, 14, wx, 32, 16); else c.rect(rtl ? G.w - wx - 12 : 12, 14, wx, 32); c.fill(); c.globalAlpha = 1; c.fillStyle = '#fff'; c.textAlign = 'center'; c.direction = 'ltr'; c.fillText(tx, rtl ? G.w - wx / 2 - 12 : 12 + wx / 2, 31); c.restore();
    };
    return G;
  }

  /* ================= the airports to choose from, and the end of a shift ================= */
  function run(box) {
    var F = B.open(T('Control Tower')), D = K.store('tower') || { s: {}, e: {} };
    function free(i) { return i === 0 || (D.s[FIELDS[i - 1].id] || 0) > 0; }
    function thumb(i) { var cv = el('canvas', { width: 480, height: 270, 'aria-hidden': 'true' }), c = cv.getContext('2d'), f = field(FIELDS[i], false), k = 1.3, mx = f.strips[0].a.x * .3 + (f.t.x + f.t.w / 2) * .7, my = f.t.y + f.t.h / 2, V = { x: mx - 480 / k / 2, y: my - 270 / k / 2, w: 480 / k, h: 270 / k }; c.scale(k, k); c.translate(-V.x, -V.y); f.wide = false; ground(c, f, V, true); var s = f.strips[0]; plane(c, { kind: 'jet', look: 0, col: i % 6, x: s.a.x + (s.b.x - s.a.x) * .62, y: s.a.y + (s.b.y - s.a.y) * .62, nose: s.dir, high: .3, shown: 1, age: .5 }, f.night); return cv; }
    F.home = function () {
      var all = FIELDS.every(function (f) { return D.s[f.id]; });
      F.page([el('p', { text: T('Draw the way to the runway for every plane, and keep them apart.') }), all ? el('p', {}, [el('strong', { text: T('Every sky is safe with you.') })]) : null,
        el('div', { class: 'kbig__grid' }, FIELDS.map(function (f, i) { var ok = free(i); return el('button', { type: 'button', class: 'kbig__pick', disabled: ok ? null : 'disabled', onclick: function () { D.s[f.id] ? choose(i) : F.play(shift(F, i, false, done)); } }, [thumb(i), el('span', {}, [el('b', { text: T(f.name) }), ok ? B.stars(D.s[f.id] || 0) : el('small', { text: '🔒' }), D.e[f.id] ? el('small', { text: '∞ ' + D.e[f.id] }) : null])]); }))].filter(Boolean));
    };
    function choose(i) { var o = F.card([el('h2', { text: T(FIELDS[i].name) }), F.button('✈️ ' + T('A shift of {0} planes', FIELDS[i].goal), function () { F.play(shift(F, i, false, done)); }), F.button('∞ ' + T('Endless sky'), function () { F.play(shift(F, i, true, done)); }), el('p', {}, [el('small', { text: T('Endless sky: how many can you bring home?') + (D.e[FIELDS[i].id] ? ' ' + T('Your record: {0}', D.e[FIELDS[i].id]) : '') })]), F.button(T('Back'), F.home, true)]); return o; }
    function done(i, endless, won, r) {
      var f = FIELDS[i], n = [], stars = !won ? 0 : r.scares === 0 ? 3 : r.scares < 3 ? 2 : 1;
      if (endless) { var rec = r.landed > (D.e[f.id] || 0); if (rec) D.e[f.id] = r.landed; K.store('tower', D); n = [el('h2', { text: T('{0} are safe', r.landed) }), el('p', { text: rec ? T('A new record!') : T('Your record: {0}', D.e[f.id]) }), F.button('↻ ' + T('Try again'), function () { F.play(shift(F, i, true, done)); })]; }
      else if (won) {
        if (stars > (D.s[f.id] || 0)) D.s[f.id] = stars; K.store('tower', D); var c1 = 0, c3 = 0; FIELDS.forEach(function (x) { if (D.s[x.id]) c1++; if (D.s[x.id] === 3) c3++; }); B.trophy('tower', c1, 8, c3); var v = B.text['§tower'] || ['The LORD shall preserve thy going out and thy coming in from this time forth, and even for evermore.', 'Psalm 121:8'];
        n = [B.stars(stars), el('h2', { text: T('Everybody is safe.') }), el('p', { text: r.scares === 0 ? T('Nobody ever came too close. A perfect shift!') : T('Mistakes: {0}. Make none for three stars.', r.scares) }), el('p', { class: 'kbig__verse' }, [v[0], el('b', { text: v[1] })]), i < 7 ? F.button(T('Next: {0}', T(FIELDS[i + 1].name)) + ' →', function () { F.play(shift(F, i + 1, false, done)); }) : null, F.button('∞ ' + T('Endless sky'), function () { F.play(shift(F, i, true, done)); }, true)].filter(Boolean);
      } else n = [el('h2', { text: T('Too close!') }), el('p', { text: T('Both pilots turned away in time, and nobody is hurt.') + ' ' + T('{0} of {1} are safe', r.landed, r.goal) }), F.button('↻ ' + T('Try again'), function () { F.play(shift(F, i, false, done)); })];
      F.card(n.concat([F.button(T('All airports'), F.home, true)]));
    }
    B.testTower = function (i, e) { var g = shift(F, i, e, function () {}); F.play(g); return g; };
    F.home();
  }
  window.KJTGames.register({ id: 'tower', cat: 'explore', icon: '🗼', name: 'Control Tower', blurb: 'Lead every plane safely to the runway, and keep them apart', daily: false, noLevels: true, run: run });
})();
