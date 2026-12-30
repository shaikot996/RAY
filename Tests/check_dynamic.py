"""Exact two-jet comparison. Read the Wolfram test's JET lines on stdin."""
import itertools as it, sys, random, re
import sympy as s
import numpy as np
lines=sys.stdin.read().splitlines()
assert "CHECKS 29/29" in lines
raw={k:s.expand(s.sympify(e.replace("^","**"))) for _,k,e in
     (line.split(maxsplit=2) for line in lines if line.startswith('JET '))}
assert len(raw)==36,len(raw)
def geometry(g,d,h):
    # Arrays d[a,i,j], h[a,b,i,j] are ordinary coordinate derivatives.
    r=range(len(g))
    inv=np.array(s.Matrix(g).inv(),object)
    di=[-inv@a@inv for a in d]
    lower=lambda a:(a.transpose(1,0,2)+a.transpose(1,2,0)-a)/2
    def raise_first(mat,a):
        return np.tensordot(mat,a,axes=1)
    c=raise_first(inv,lower(d))
    dc=[raise_first(di[i],lower(d))+raise_first(inv,lower(h[i])) for i in r]
    ric=np.array([[sum(dc[k][k,i,j]-dc[j][k,i,k]+
        sum(c[k,k,l]*c[l,i,j]-c[k,j,l]*c[l,i,k] for l in r) for k in r)
        for j in r] for i in r],object)
    return c,ric,np.trace(inv@ric),inv
def test(n,seed):
    rng=random.Random(seed)
    ix=range(n);D=n+4;I=s.Integer
    rand=lambda:I(rng.randint(-2,2))
    def array(shape,fn):
        return np.array([fn(*p) for p in it.product(*map(range,shape))],object).reshape(shape)
    def sym():
        x=array((n,n),lambda i,j:rand())
        return x+x.T
    b=np.eye(n,dtype=object)*I(1)
    if n>1:b[0,1]=I(1)
    m=b.T@b
    d=np.array([sym() for _ in range(n+1)])
    h=np.array([[sym() for _ in range(n+1)] for _ in range(n+1)])
    h=h+h.swapaxes(0,1)
    a=array((n+1,),lambda i:rand())
    a2=array((n+1,n+1),lambda i,j:rand());a2=a2+a2.T
    al=[rand() for _ in range(6)];lt=rand()
    if seed in (0,1,2):d*=0;h*=0
    if seed in (0,1):a*=0;a2*=0
    if seed==0:al=[I(0)]*6;lt=I(0)
    if seed==1:al=al[:2]*3
    if seed==3:d[0]*=0;h[0]*=0;h[:,0]*=0
    if seed==4:d[0]=2*m;h[0,0]=6*m;h[0,1:]=2*d[1:];h[1:,0]=2*d[1:]
    # Build the full metric jet without using any projected curvature formula.
    g=np.eye(D,dtype=object)*I(1);g[0,0]=I(-1);g[4:,4:]=m
    dg=np.zeros((D,D,D),object)*I(1);ddg=np.zeros((D,D,D,D),object)*I(1)
    coords=[0]+list(range(4,D))
    for i,u in enumerate(coords):
        dg[u,4:,4:]=d[i]
        for j,w in enumerate(coords):ddg[u,w,4:,4:]=h[i,j]
    for z in range(4):
        rate=2*a.copy();rate[0]+=2*lt if z==0 else al[2*z-2]
        second=2*a2.copy();second[0,0]+=-2*lt**2 if z==0 else al[2*z-1]
        for i,u in enumerate(coords):
            dg[u,z,z]=g[z,z]*rate[i]
            for j,w in enumerate(coords):ddg[u,w,z,z]=g[z,z]*(second[i,j]+rate[i]*rate[j])
    C,R,S,_=geometry(g,dg,ddg);G=R-g*S/2
    gam,ric,curv,inv=geometry(m,d[1:],h[1:,1:])
    vel=d[0]/2;acc=h[0,0]/2;gra=a[1:];mix=a2[0,1:]
    hes=a2[1:,1:]-np.tensordot(gra,gam,axes=1)
    cov=array((n,n,n),lambda i,j,k:h[i+1,0,j,k]/2-sum(
        gam[l,i,j]*vel[l,k]+gam[l,i,k]*vel[j,l] for l in ix))
    arrays=dict(gam=gam,ric=ric,inv=inv,met=m,vel=vel,acc=acc,gra=gra,mix=mix,hes=hes,cov=cov)
    scalars=dict(zip('aa ab ac ad ae af'.split(),al),lt=lt,at=a[0],att=a2[0,0],curv=curv,n=I(n))
    count=0
    cache={}
    def check(key,expected,**free):
        nonlocal count
        val=0
        for term in s.Add.make_args(raw[key]):
            factors=[];coef=I(1)
            for x,e in term.as_powers_dict().items():
                name=str(x)
                if x.is_Number:coef*=x**e
                elif name in scalars:coef*=scalars[name]**e
                else:factors.extend([(name[:3],name[3:])]*int(e))
            labels=''.join(j for _,j in factors)
            dummy=sorted(set(labels)-free.keys())
            assert all(labels.count(i)==2 for i in dummy),(key,labels)
            ck=(tuple(factors),tuple((i,free[i]) for i in sorted(set(labels)&free.keys())))
            if ck not in cache:
                total=0
                for values in it.product(ix,repeat=len(dummy)):
                    sub=dict(zip(dummy,values),**free)
                    total+=s.prod(arrays[x][tuple(sub[j] for j in idx)] for x,idx in factors)
                cache[ck]=total
            val+=coef*cache[ck]
        assert val==expected,(seed,n,key,free,val,expected)
        count+=1
    check('RicciScalar',S);check('connttt',C[0,0,0])
    check('CompactRicciScalar',S);check('CompactEinsteinTT',G[0,0])
    check('Trace',np.trace(inv@vel));check('TraceSquare',np.trace(inv@vel@inv@vel))
    check('TraceDerivative',np.trace(inv@acc-2*inv@vel@inv@vel))
    for i in range(1,4):
        check('conntii'+str(i),C[0,i,i]);check('conniti'+str(i),C[i,0,i])
    for prefix,T in [('Ricci',R),('Einstein',G)]:
        check(prefix+'TT',T[0,0])
        for i in range(1,4):
            check(prefix+'II'+str(i),T[i,i])
            assert all(T[i,j]==0 for j in range(D) if i!=j)
        for k in ix:
            check(prefix+'TK',T[0,k+4],k=k)
            for l in ix:check(prefix+'KL',T[k+4,l+4],k=k,l=l)
    for k in ix:
        check('connttk',C[0,0,k+4],k=k);check('connktt',C[k+4,0,0],k=k)
        check('conniik',C[1,1,k+4],k=k)
        for i in range(1,4):check('connkii'+str(i),C[k+4,i,i],k=k)
        for l in ix:
            check('conntkl',C[0,k+4,l+4],k=k,l=l);check('connktl',C[k+4,0,l+4],k=k,l=l)
            check('TraceFree',vel[k,l]-np.trace(inv@vel)*m[k,l]/n,k=k,l=l)
            check('InverseDerivative',(-2*inv@vel@inv)[k,l],k=k,l=l)
            for p in ix:check('connpkl',gam[p,k,l],p=p,k=k,l=l)
    return count
cases=[(n,i) for n in [1,2,3] for i in range(10)]+[(6,11),(7,12)]
print(sum(test(*case) for case in cases),'exact comparisons across',len(cases),'metric jets')
