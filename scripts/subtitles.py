from cues import starts
import textwrap
def label(t):
    m=round(t*1000)
    return '00:%02d:%02d,%03d'%(m//60000,(m%60000)//1000,m%1000)
# Cue points selected at pauses in the individual recorded takes.
lines=[
[(.16,"For years, sailors heard an echo that made no sense."),(4.31,"Their instruments found the bottom of the ocean…"),(6.96,"hundreds of meters above the seabed."),9.39],
[(.05,"And then, at dusk…"),(2.51,"the bottom began to rise."),5.07],
[(.14,"It was alive."),(1.94,"Tiny fish, squid, and drifting animals,"),(4.6,"so thick in the darkness that together,"),(8.14,"they sent back an echo powerful enough"),(10.60,"to impersonate the floor of the sea."),13.31],
[(.02,"One day in the eastern Pacific,"),(2.63,"the center of those echoes lay three hundred and thirty meters down."),(7.05,"That night… just ninety-two."),9.91],
[(0,"In daylight, the deep offers shelter."),(3.22,"Under cover of darkness, they rise to feed."),6.99],
[(.16,"Cross the surface. Listen."),2.89],
[(0,"On a spring night over Belgium and the Netherlands,"),(3.32,"weather radar picked up another migration."),(6.48,"Layer upon layer of birds…"),(9.29,"flying through what looked, from the ground, like empty sky."),13.64],
[(.08,"To measure all this movement,"),(2.16,"you need something you can trust to stand still."),5.38],
[(.08,"In the Amazon, even the ground will let you down."),3.83],
[(0,"Watch the water climb the trunks of the trees."),(3.46,"Every season, the rivers spread into the forest."),(7.16,"The flood leaves a mark."),(9.18,"But a mark on a tree can only tell you how high the water rose…"),(13.73,"relative to the tree."),15.69],
[(0,"In the Brazilian city of Manaus,"),(2.20,"a receiver measures its position against satellites in orbit."),(5.91,"As water collects across the basin,"),(8.30,"its weight presses down on the crust of the Earth."),11.46],
[(.01,"In twenty fourteen, between June and November,"),(3.8,"as the waters receded,"),(5.56,"the ground beneath that receiver rose more than six centimeters."),9.90],
[(.10,"A forest can move under the weight of water."),(3.73,"What could move the air… around an entire planet?"),7.74],
[(.03,"January fifteenth, twenty twenty-two."),(3.39,"In the South Pacific, a volcano erupts near the islands of Tonga."),8.12],
[(.0,"The violence of the eruption compresses the air."),(3.46,"A pressure wave spreads out from the volcano,"),(6.39,"racing across the surface of the Earth"),(8.68,"at more than three hundred meters a second."),11.95],
[(0,"Nine hours later, in Baton Rouge, Louisiana,"),(3.48,"a handmade pressure sensor registers a change."),(6.96,"The signal we heard at the beginning…"),(8.98,"was that measurement, turned into sound."),11.95],
[(0,"Now follow the other side of the wave."),(2.56,"The part that set out in the opposite direction."),(5.62,"Over oceans. Across continents."),(8.32,"Past the point on Earth farthest from the eruption."),11.59],
[(0,"To reach the very same instrument,"),(2.44,"this part of the wave must travel more than twenty-nine thousand kilometers."),7.77],
[(.08,"In Louisiana, midnight comes and goes."),3.64],
[(.09,"Seventeen hours after the first signal…"),(3.18,"the second arrives."),4.63]]
import re
j=1
with open("build/The-Invisible-Planet.en.srt","w") as out:
 for a,t,ref in zip(lines,starts,open("src/lines.txt")):
    clean=lambda v:re.sub('[^a-z]','',v.lower())
    assert clean(' '.join(x[1] for x in a[:-1]))==clean(re.sub(r'\[.*?\]','',ref)),ref
    for k,(off,line) in enumerate(a[:-1]):
        end=(a[k+1][0]-.085) if k+2<len(a) else a[-1]
        w=42
        while w>31 and len(textwrap.wrap(line,w-1))==2:w-=1
        text=textwrap.fill(line,w)
        print(j,file=out)
        print(label(off+t),'-->',label(end+t),file=out)
        print(text+'\n',file=out)
        j+=1
