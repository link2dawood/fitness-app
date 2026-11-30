# Fitness Pro Android size reduction report

30 November 2026

**Pehla kaam workout photos optimize karna hai.** 17 November ka available universal release APK 611,642,869 bytes (583.31 MiB) hai. Is APK ko ZIP archive ke taur par inspect kiya gaya. Workout artwork aur exercise animation assets mil kar 470.52 MiB hain, yani takreeban 81% APK. Google Play download aur installed storage alag measurements hain aur is audit mein measure nahi hue.

## Release APK mein jagah kahan lag rahi hai?

| Packaged content | Compressed entry size |
|---|---:|
| Workout photos aur posters | 299.00 MiB |
| Challenge avatar folder, animation sheets samait | 171.52 MiB |
| Teen WAV music tracks | 30.01 MiB |
| Body, UI, reviews aur doosri images | 27.59 MiB |
| Teen CPU architectures ki native libraries | 54.08 MiB |
| Baqi entries | 0.87 MiB |

Table ZIP entries ke bytes dikhati hai. APK mein archive overhead bhi shamil hai. 5 November ke audit mein release APK 341.44 MiB tha. Available 17 November wala APK us se taqreeban 242 MiB bara hai.

## Priority ke mutabiq fixes

| Priority | Kya karna hai | Kaise verify karna hai |
|---|---|---|
| P1 — Workout photos | Source folder mein 143 PNGs 259.7 MiB lete hain. Opaque photographic PNGs ko JPEG quality 85 se shuru kar ke optimize karein. Alpha wale cutouts preserve karein. Static aur dynamically generated paths dono update karein, phir purani copies bundled folder se bahar rakhein. | Male aur female profiles par Home, Search aur workout detail mein crop, sharpness aur missing assets check karein. Same architecture ka release APK rebuild kar ke actual saving record karein. |
| P1 — Animation sheets | 171.52 MiB wale challenge folder par alag encoding trial karein. Transparent sheets ke liye lossless WebP ka ek sample compare karein. Pehle trial mein frame dimensions aur grid same rakhein. | Animation ke first aur last frames, transparent edges aur playback real phone par check karein. Archive size aur runtime memory dono compare karein. |
| P2 — Music | Teen WAV tracks ko compressed audio format mein trial karein. References aur playback service update karein. | Workout mein har track ka start, pause, resume aur loop check karein. 30.01 MiB baseline se saving nikalein. |
| P2 — Android distribution | Play ke liye release app bundle aur direct APK sharing ke liye per-ABI APK banayein. | Is archive ke ARM64 build se doosri do architectures ki native libraries hatne ki estimated saving 35.78 MiB hai. Final ARM64 artifact measure karein. |

### Photo compression trial

Alphabetical order mein pehli paanch `beginner_*.png` photos li gayin. Paanchon RGB photos ko original dimensions par memory mein JPEG quality 85 par encode kiya gaya. Input **9.67 MiB**, output **0.81 MiB**, sample saving **91.6%** thi. Ye byte-size trial tha. Detail screen par visual quality ki approval aur poori library ki actual saving abhi verify karni hai.

## Phone par RAM kam karne ka plan

Connected phone par foreground app ki do readings mein total PSS **599–604 MiB** tha. Pehli reading mein **261 MiB graphics** aur **213 MiB Private Other** tha. Installed build par Android ka `DEBUGGABLE` flag tha. Release RAM baseline aur individual images ka hissa abhi verify karna hai.

1. **Discover thumbnails aur Training collage pehle fix karein.** Decode width ko display width aur device pixel ratio ke hisaab se set karein. 1254 × 1254 square image 4 bytes per pixel par lagbhag 6 MiB leti hai. Usi photo ka 240 × 240 decode takreeban 0.22 MiB leta hai. JPEG conversion se package chhota hota hai, jabke decoded dimensions kam karne se RAM bachti hai.
2. **Tabs aur lists zaroorat par load karein.** Home mein Discover ko pehli visit par mount karein aur Training ki lambi offscreen lists lazily build karein. Tab dobara khol kar scroll position aur profile artwork verify karein.
3. **Same phone par before/after comparison karein.** Ek hi profile aur routine ke saath release build cold launch karein. Training, Discover, workout detail aur Training par wapsi ke baad har stage par `adb shell dumpsys meminfo com.example.fitness_pro` record karein. Dono builds mein har stage par barabar waqt wait karein. Total PSS, Graphics aur Private Other compare karein. Agar workout detail par peak aaye to animation sheets aur exercise previews ko alag measure karein.

**Pehli delivery ka scope:** workout photo conversion aur thumbnail decode sizing. Dono changes ko alag measure karne se APK saving aur RAM saving ka asar wazeh hoga.
