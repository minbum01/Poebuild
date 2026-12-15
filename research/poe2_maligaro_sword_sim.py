import math
W=100; a=1.5; asc=1.3
Tm=1/(a*1.30); k=3; MX=20
disk_hit=0.36*W; dt_disk=0.15
Sd=0.30*disk_hit*asc          # stored per impale
pay=Sd*1.8
sb_time=1/a; sb_every=10.0      # Sandblast recast
def sim(Ntarget, cycles=30):
    t=0; stack=20.0; nextdisk=0.0; res=[]
    tot={'blade':0,'poison':0,'pay':0,'ext':0,'disk':0,'dpois':0}
    T0=None
    for c in range(cycles):
        start=t
        # channel start
        t+=0.5*Tm; n=0; hits=0
        while n<Ntarget:
            t+=Tm; hits+=1
            # disk hits accumulated up to t
            while nextdisk<=t:
                stack=min(MX,stack+1); nextdisk+=dt_disk
            e=min(k,stack,Ntarget-n); stack-=e; n+=e
            if hits>60: break
        t+=0.3*Tm
        # sandblast recast share
        t+=sb_time*( (t-start)/sb_every )
        while nextdisk<=t:
            stack=min(MX,stack+1); nextdisk+=dt_disk
        C=t-start
        blade=0.33*W*n*1.5
        P=blade*0.2*6
        pois=P*min(4,C)
        if c>=10:
            if T0 is None: T0=start
            tot['blade']+=blade; tot['poison']+=pois; tot['pay']+=n*pay
            tot['ext']+=0.10*W*hits; tot['disk']+=disk_hit/dt_disk*C
            tot['dpois']+=0.2*disk_hit*max(0,C-4)
            res.append((n,hits,C))
    T=t-T0
    return T,tot,res[-1]
for N in (20,30,40,50):
    T,tot,last=sim(N)
    s=sum(tot.values())
    print(N,last,{k:round(v/T) for k,v in tot.items()},'DPS',round(s/T))
