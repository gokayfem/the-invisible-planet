# The Invisible Planet

**Second cut · Field notes for a five-minute film**

At 07:37 in Baton Rouge a pressure sensor registers a change. The film gives the instant a sound, then leaves Louisiana. In the Pacific, a false seabed rises. Over Europe, a sky fills with birds. In Brazil, the ground itself moves. Each scene starts with a familiar image and ends with the instrument that changes how we see it.

## 00:00 · The title shot

Earth, sunrise and the pressure ring are drawn by the film renderer. The design imagines a viewpoint for the poster. The arc, cloud banks, coastal glints and light direction in this shot are illustrative. The pressure mapping begins later in the scientific sequence. The title uses custom vector outlines, and the standalone artwork and the opening shot share a camera.

## 00:02 and 04:40 · The signal

On 15 January 2022, atmospheric pressure at Ridge station in Louisiana changed about 9 hours 23 minutes after the Hunga Tonga–Hunga Ha’apai eruption. The other arrival came about 26 hours 24 minutes after the eruption. The local clock had crossed midnight. The elapsed time between the two was about 17 hours and 2 minutes.

Chunyan Li reports both measurements in [iScience, Tables 1 and 5](https://doi.org/10.1016/j.isci.2022.105356). The instrument on screen is an imagined macro view. The etched date, illuminated ring, ripples and sound are artistic encodings. The pressure waveform and actual sound of the eruption are absent from the film.

The spacing between the two main notes compresses each real hour to about 16.2 seconds. Each note also carries a quieter series of echoes. In the first series, the echoes are 469 milliseconds apart. In the second, they are 1.32 seconds apart. The rule is 50 milliseconds for each hour of travel from Tonga. Listen for the space opening up inside the second note.

## 00:15 · Nightfall

**Pacific Ocean, 27 May 2011.** At station 114 on leg 6 of Malaspina, the weighted mean depth of acoustic backscatter across the upper 1,000 m was 330 m by day and 92 m at night. The gold marker follows those two observations. The other layers use 20 more station pairs from the same leg. The ascent is interpolated. The ripples and the swimming animals are illustrative. An acoustic average describes a distribution of echoes, so the 238 m difference cannot be assigned to an individual fish.

The [PANGAEA station summaries](https://doi.org/10.1594/PANGAEA.926619) were compiled by Thor Aleksander Klevjer, Udane Martinez, Guillermo Boyra, Anders Røstad, Stein Kaartvedt and Xabier Irigoien in 2021. The film selects, rescales and animates their day and night values under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [underlying study](https://doi.org/10.1038/srep19873) explains how scattering layers vary across the ocean.

**Belgium and the Netherlands, 7–8 April 2013.** The sky becomes an altitude plot. Read left to right from 17:00 to 05:00 UTC. The vertical scale runs from sea level to 4 km. Brighter and warmer regions indicate higher mean bird density. The square-root scale preserves faint layers. The film groups valid density observations from Jabbeke, Wideumont, Zaventem, De Bilt and Den Helder into five-minute bins and 200 m altitude bands. The silhouettes illustrate migration. The radar profiles measure groups, without individual flight paths.

The data come from the [ENRAM case study](https://zenodo.org/records/57265) and its [altitude profiles](https://github.com/aloftdata/case-study/tree/master/data/bird-migration-altitude-profiles), by Peter Desmet, Hans van Gasteren, Judy Shamoun-Baranes and Hidde Leijnse. See also the [published radar analysis](https://doi.org/10.1371/journal.pone.0160106).

## 01:45 · The Weight of Rain

The camera moves from a drop on a leaf to a floodplain, then finds the NAUS satellite receiver near Manaus. The chart shows changes in the receiver’s height. The June 2014 monthly median sets zero. November’s median was **65.39 mm higher**. This is the observed difference between two monthly medians. Several effects contribute to any one geodetic station’s height record.

The 3D forest and the forest refracted through the drop share a single procedurally generated stand of trees. The dark band on the bark marks an illustrative high-water line.

The line uses seven-day moving medians, with gaps interpolated. Gold points mark separate calendar-month medians. The receding water and the forest are reconstructions. For the science behind the regional response to seasonal water storage, see the [study of crustal loading at Manaus](https://doi.org/10.1029/2005GL023491).

The [Nevada Geodetic Laboratory at the University of Nevada, Reno](https://geodesy.unr.edu/NGLStationPages/stations/NAUS.sta) supplies the [IGS20 daily NAUS series](https://geodesy.unr.edu/gps_timeseries/IGS20/tenv3/IGS20/NAUS.tenv3). The film uses the height column in meters, then converts offsets to millimeters. The geographic outlines come from the public-domain [Natural Earth](https://www.naturalearthdata.com/) 1:50m land polygons and 1:10m river centerlines. River widths are stylized to stay visible.

## 02:55 · The Wave That Came Back

The expanding ring follows an idealized spherical Earth. At 03:45 the plot separates observations from that reconstruction. Each pair of points gives a station’s elapsed time for the first and second arrivals. Distance from Tonga increases to the right. The blue points climb. The gold ones fall. A station farther along the short path has less distance left on the complementary path. This reversal is the clue to the ending.

The film uses 182 stations for which both times could be parsed in [Chunyan Li’s 2022 paper, Tables 1–8](https://pmc.ncbi.nlm.nih.gov/articles/PMC9626683/), adapted under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). For the chart, great-circle distances are calculated from station coordinates on a sphere of radius 6,371 km. Each plotted time also triggers a chime, at 0.18 seconds per measured hour. The time scale changes between sequences. The camera and smooth wavefront interpolate the journey. The station values stay discrete.

The two arcs to Louisiana measure approximately **10,627 km** and **29,403 km**. The interval recorded at Ridge is the difference between their travel times. A complete circuit would take much longer.

## Terrain and weather

The globe draws elevation and bathymetry from [NOAA’s ETOPO1 Ice Surface grid](https://www.ncei.noaa.gov/products/etopo-global-relief-model). C. Amante and B. W. Eakins describe this 2009 release in [NOAA Technical Memorandum NESDIS NGDC-24](https://doi.org/10.7289/V5C8276M). The production averages three-by-three samples from the one-arc-minute grid, then computes slope lighting and colors the ocean by depth. Elevation is exaggerated for visibility. The painted-looking colors, snow cover, astronomical lighting and clouds are procedural. They do not describe conditions observed on the day of the eruption.

The eruption is a dramatization with compressed time and artistic camera moves. The shader integrates a changing volume of ash with simulated scattering. Its shape, flashes and steam do not represent measured plume dimensions, a weather reconstruction or a scientific fluid simulation.

## Production

All 7,200 images were drawn by code. A custom Metal renderer combines distance fields, procedural materials, numerical maps, volume integration, animated geometry and a stroke alphabet. No photographs, footage, generated stills, premade models or imported typefaces are used. The simulated lighting, clouds, animal motion, water and eruption convey scale and atmosphere.

Twenty English takes use [Eleven v4 on fal](https://fal.ai/models/elevenlabs/tts/eleven-v4) with voice `ppLqTilh7rH7fbUVlXsf`. The score, percussion, wingbeats, splashes, distant thunder, sensor notes and reverberation are synthesized in code. The final stereo track runs at 48 kHz. The two film files have optional English dialogue subtitles.

The visual references were [Winter Mail](https://github.com/gokayfem/winter-mail), [After Rain](https://github.com/gokayfem/after-rain) and [First Song](https://github.com/gokayfem/first-song). The implementation uses original Metal code written for this film.
