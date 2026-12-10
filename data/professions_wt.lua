--------------------------------------------------
-- WeintCodex :: Berufe - Herkunft aus einer dritten Sammlung (1.1.2.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_wt_recipesources.py - nicht von Hand
-- aendern. Herkunft (nur fuer Betreuer): What's Training? - Recipe Sources
-- 12.0.0, Teil Camelot (Forever), MIT, nur Daten. Art `community`.
-- Nur Rezepte des Bestands, zu denen data/professions_nf.lua keine Herkunft
-- kennt. Zeilen wie P.NF_SRC (Haendler ohne Preis, Gegner ohne Chance).
-- Gelesen von modules/professions.lua (PRO.NFSources, nach Naowh).
--------------------------------------------------

local P = WeintCodex.ProfessionData
if not P then return end

P.WT_SRC = {
    [3450] = "w\t",
    [9513] = "v\t6779\tSmudge Thunderwood\t\t1416\t86\t79.4\t\nq\t2359\tKlaven's Tower\t20\tA\t7024\tAgent Kearnen\tA\t1436\t68.49\t70.08\nq\t2478\tMission: Possible But Not Probable\t20\tH\t7233\tTaskmaster Fizzule\t\t1413\t55.44\t5.56",
    [9972] = "q\t2773\tThe Mithril Kid\t40\t\t7804\tTrenton Lighthammer\t\t1446\t51.41\t28.75",
    [9979] = "q\t2772\tThe World At Your Feet\t40\t\t7804\tTrenton Lighthammer\t\t1446\t51.41\t28.75",
    [9980] = "q\t2771\tA Good Head On Your Shoulders\t40\t\t7804\tTrenton Lighthammer\t\t1446\t51.41\t28.75",
    [10550] = "d\tBristleback Nomad\t253524\t\t\t\nd\tBristleback Thornweaver\t253525\t\t\t\nd\tBristleback Skullcrusher\t253526\t\t\t",
    [12062] = "d\tMaraudine Stormer\t4658\t\t\t",
    [12063] = "v\t253140\tMolkar\t\t1443\t35.68\t92.23\t\nv\t253139\tGorhak\t\t1443\t66.2\t79.4\t",
    [12083] = "d\tFiremane Flamecaller\t4334\t\t\t",
    [12087] = "d\tGlassweb Spider\t5856\t\t\t",
    [12090] = "d\tHatecrest Serpent Guard\t5333\t\t\t",
    [19435] = "q\t6032\tSacred Cloth\t50\t\t11557\tMeilosh\t\t1448\t65.69\t2.81",
    [24801] = "q\t8313\tSharing the Knowledge\t54\t\t",
    [26011] = "q\t8798\tA Yeti of Your Own\t55\t\t10305\tUmi Rumplesnicker\t\t1452\t60.88\t37.62",
    [1229432] = "q\t96031\tCamping 101: Leatherworking\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97906\tCamping 101: Leatherworking\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97922\tCamping 101: Leatherworking\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97934\tCamping 101: Leatherworking\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97946\tCamping 101: Leatherworking\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97958\tCamping 101: Leatherworking\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97969\tCamping 101: Leatherworking\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1229504] = "q\t96102\tCamping 101: Tailoring\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97937\tCamping 101: Tailoring\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97961\tCamping 101: Tailoring\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97972\tCamping 101: Tailoring\t4\tH\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1229517] = "q\t96056\tCamping 101: Skinning\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97908\tCamping 101: Skinning\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97924\tCamping 101: Skinning\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97936\tCamping 101: Skinning\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97949\tCamping 101: Skinning\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97960\tCamping 101: Skinning\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97971\tCamping 101: Skinning\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1229705] = "q\t96055\tCamping 101: Herbalism\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97905\tCamping 101: Herbalism\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97921\tCamping 101: Herbalism\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97933\tCamping 101: Herbalism\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97944\tCamping 101: Herbalism\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97957\tCamping 101: Herbalism\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97968\tCamping 101: Herbalism\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1229745] = "q\t96050\tCamping 101: Fishing\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97904\tCamping 101: Fishing\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97920\tCamping 101: Fishing\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97932\tCamping 101: Fishing\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97943\tCamping 101: Fishing\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97956\tCamping 101: Fishing\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97967\tCamping 101: Fishing\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1230117] = "q\t96047\tCamping 101: First Aid\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97903\tCamping 101: First Aid\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97919\tCamping 101: First Aid\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97931\tCamping 101: First Aid\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97942\tCamping 101: First Aid\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97955\tCamping 101: First Aid\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97965\tCamping 101: First Aid\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1230161] = "q\t96046\tCamping 101: Mining\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97907\tCamping 101: Mining\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97923\tCamping 101: Mining\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97935\tCamping 101: Mining\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97948\tCamping 101: Mining\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97959\tCamping 101: Mining\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97970\tCamping 101: Mining\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1230564] = "q\t96045\tCamping 101: Alchemy\t4\tA\t1246\tVosur Brakthel\tA\t1455\t66.33\t55.69\nq\t97899\tCamping 101: Alchemy\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97915\tCamping 101: Alchemy\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97927\tCamping 101: Alchemy\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97938\tCamping 101: Alchemy\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97951\tCamping 101: Alchemy\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t97963\tCamping 101: Alchemy\t4\t\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1230643] = "q\t96059\tCamping 101: Enchanting\t4\tA\t11065\tThonys Pillarstone\tA\t1455\t60.27\t45.37\nq\t97901\tCamping 101: Enchanting\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97917\tCamping 101: Enchanting\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97929\tCamping 101: Enchanting\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97940\tCamping 101: Enchanting\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97953\tCamping 101: Enchanting\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t98284\tCamping 101: Enchanting\t4\tH\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79\nq\t98286\tCamping 101: Enchanting\t4\tA\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1230656] = "q\t96058\tCamping 101: Engineering\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97902\tCamping 101: Engineering\t4\tH\t265809\tBrakk\tH\t1411\t52.02\t47.3\nq\t97918\tCamping 101: Engineering\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97930\tCamping 101: Engineering\t4\tH\t265810\tKaga Wildhoof\tH\t1412\t46.18\t67.3\nq\t97941\tCamping 101: Engineering\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97954\tCamping 101: Engineering\t4\tH\t265812\tEleanor Shackleton\tH\t1420\t57.28\t55.49\nq\t98285\tCamping 101: Engineering\t4\tH\t251684\tStrange Hermit\t\t2521\t53.96\t38.9",
    [1248515] = "d\tFlamekin Torcher\t9778\t\t\t",
    [1249107] = "d\tMor Grayhoof\t16080\t\t\t",
    [1250148] = "q\t92433\tNow We're Cooking\t54\tA\t249968\tHnaz Blunderflame\tA\t2482\t15.64\t49.99\nq\t97119\tNow We're Cooking\t54\tH\t244512\tOrtak Lomgok\tH\t2482\t12.93\t52.85",
    [1251744] = "q\t2203\tBadlands Reagent Run II\t40\tH\t6868\tJarkal Mossmeld\tH\t1418\t2.42\t46.06\nq\t2501\tBadlands Reagent Run II\t40\tA\t1470\tGhak Healtouch\tA\t1432\t37.07\t49.38",
    [1252342] = "d\tScarlet Paladin\t1834\t\t\t",
    [1254990] = "d\tSwamp Talker\t950\t\t\t",
    [1255015] = "d\tGordok Ogre-Mage\t11443\t\t\t",
    [1255020] = "d\tFlamekin Sprite\t9777\t\t\t",
    [1255023] = "d\tScourge Soldier\t8523\t\t\t",
    [1255075] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255076] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255077] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255078] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255079] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255080] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255081] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255143] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255144] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255145] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1255146] = "v\t258306\tGranny Finespindle\tA\t1455\t39.2\t33.4\t",
    [1257490] = "d\tPlague Ravager\t8520\t\t\t",
    [1257493] = "d\tWithered Protector\t7149\t\t\t",
    [1262980] = "b\tShadetooth",
    [1262982] = "b\tHoundmaster Loksey\nb\tThe Beast",
    [1262985] = "b\tLady Anacondra",
    [1263070] = "b\tTendris Warpwood",
    [1263425] = "q\t96057\tCamping 101: Tailoring\t4\tA\t265813\tEric Brighthammer\tA\t1426\t46.65\t53.88\nq\t97925\tCamping 101: Tailoring\t4\tA\t263399\tSam Sarsaparilla\tA\t1429\t44.9\t63.36\nq\t97950\tCamping 101: Tailoring\t4\tA\t265811\tLyreena Duskblade\tA\t1438\t57.58\t56.64\nq\t97973\tCamping 101: Tailoring\t4\tA\t263664\tRaan Wildwind\t\t2521\t41.69\t44.79",
    [1266930] = "d\tAbomination\t8545\t\t\t",
    [1297126] = "v\t15293\tAendel Windspear\t\t1451\t62.4\t50\t",
    [1297129] = "v\t15293\tAendel Windspear\t\t1451\t62.4\t50\t",
}
