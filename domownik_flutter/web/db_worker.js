(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.pS(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.t(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.kR(b)
return new s(c,this)}:function(){if(s===null)s=A.kR(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.kR(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
kV(a,b,c,d){return{i:a,p:b,e:c,x:d}},
k8(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.kT==null){A.pE()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.c(A.kD("Return interceptor for "+A.r(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.jw
if(o==null)o=$.jw=A.k7(n)
p=q[o]}if(p!=null)return p
p=A.pJ(a)
if(p!=null)return p
if(typeof a=="function")return B.a2
s=Object.getPrototypeOf(a)
if(s==null)return B.F
if(s===Object.prototype)return B.F
if(typeof q=="function"){o=$.jw
if(o==null)o=$.jw=A.k7(n)
Object.defineProperty(q,o,{value:B.v,enumerable:false,writable:true,configurable:true})
return B.v}return B.v},
li(a,b){if(a<0||a>4294967295)throw A.c(A.a9(a,0,4294967295,"length",null))
return J.nl(new Array(a),b)},
lj(a,b){if(a<0)throw A.c(A.U("Length must be a non-negative integer: "+a,null))
return A.t(new Array(a),b.h("o<0>"))},
nl(a,b){var s=A.t(a,b.h("o<0>"))
s.$flags=1
return s},
nm(a,b){return J.mK(a,b)},
bD(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.cC.prototype
return J.e8.prototype}if(typeof a=="string")return J.aP.prototype
if(a==null)return J.cD.prototype
if(typeof a=="boolean")return J.e7.prototype
if(Array.isArray(a))return J.o.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.ba.prototype
if(typeof a=="bigint")return J.a_.prototype
return a}if(a instanceof A.k)return a
return J.k8(a)},
dD(a){if(typeof a=="string")return J.aP.prototype
if(a==null)return a
if(Array.isArray(a))return J.o.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.ba.prototype
if(typeof a=="bigint")return J.a_.prototype
return a}if(a instanceof A.k)return a
return J.k8(a)},
bE(a){if(a==null)return a
if(Array.isArray(a))return J.o.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.ba.prototype
if(typeof a=="bigint")return J.a_.prototype
return a}if(a instanceof A.k)return a
return J.k8(a)},
pz(a){if(typeof a=="number")return J.cE.prototype
if(typeof a=="string")return J.aP.prototype
if(a==null)return a
if(!(a instanceof A.k))return J.bk.prototype
return a},
pA(a){if(typeof a=="string")return J.aP.prototype
if(a==null)return a
if(!(a instanceof A.k))return J.bk.prototype
return a},
ma(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.a6.prototype
if(typeof a=="symbol")return J.ba.prototype
if(typeof a=="bigint")return J.a_.prototype
return a}if(a instanceof A.k)return a
return J.k8(a)},
M(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.bD(a).X(a,b)},
mJ(a,b){if(typeof b==="number")if(Array.isArray(a)||A.mc(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.bE(a).n(a,b)},
kY(a,b,c){if(typeof b==="number")if((Array.isArray(a)||A.mc(a,a[v.dispatchPropertyName]))&&!(a.$flags&2)&&b>>>0===b&&b<a.length)return a[b]=c
return J.bE(a).q(a,b,c)},
kZ(a,b){return J.bE(a).F(a,b)},
co(a,b,c){return J.ma(a).de(a,b,c)},
mK(a,b){return J.pz(a).ac(a,b)},
kp(a,b){return J.bE(a).C(a,b)},
mL(a){return J.ma(a).ga4(a)},
a5(a){return J.bD(a).gv(a)},
ap(a){return J.bE(a).gu(a)},
cp(a){return J.dD(a).gj(a)},
mM(a){return J.bD(a).gA(a)},
mN(a,b,c){return J.bE(a).dB(a,b,c)},
mO(a,b,c,d,e){return J.bE(a).E(a,b,c,d,e)},
kq(a,b){return J.bE(a).S(a,b)},
mP(a,b){return J.pA(a).dX(a,b)},
aK(a){return J.bD(a).i(a)},
z:function z(){},
e7:function e7(){},
cD:function cD(){},
G:function G(){},
aQ:function aQ(){},
em:function em(){},
bk:function bk(){},
a6:function a6(){},
a_:function a_(){},
ba:function ba(){},
o:function o(a){this.$ti=a},
e6:function e6(){},
hn:function hn(a){this.$ti=a},
dF:function dF(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
cE:function cE(){},
cC:function cC(){},
e8:function e8(){},
aP:function aP(){}},A={kv:function kv(){},
l4(a,b,c){if(t.Q.b(a))return new A.d7(a,b.h("@<0>").M(c).h("d7<1,2>"))
return new A.b6(a,b.h("@<0>").M(c).h("b6<1,2>"))},
lk(a){return new A.bc("Field '"+a+"' has been assigned during initialization.")},
ns(a){return new A.bc("Field '"+a+"' has not been initialized.")},
nr(a){return new A.bc("Field '"+a+"' has already been initialized.")},
aU(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
kC(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eX(a,b,c){return a},
kU(a){var s,r
for(s=$.bA.length,r=0;r<s;++r)if(a===$.bA[r])return!0
return!1},
hV(a,b,c,d){A.ae(b,"start")
if(c!=null){A.ae(c,"end")
if(b>c)A.w(A.a9(b,0,c,"start",null))}return new A.cY(a,b,c,d.h("cY<0>"))},
nx(a,b,c,d){if(t.Q.b(a))return new A.cw(a,b,c.h("@<0>").M(d).h("cw<1,2>"))
return new A.be(a,b,c.h("@<0>").M(d).h("be<1,2>"))},
lz(a,b,c){var s="count"
if(t.Q.b(a)){A.eZ(b,s)
A.ae(b,s)
return new A.bH(a,b,c.h("bH<0>"))}A.eZ(b,s)
A.ae(b,s)
return new A.aD(a,b,c.h("aD<0>"))},
e5(){return new A.ar("No element")},
lh(){return new A.ar("Too few elements")},
aX:function aX(){},
dM:function dM(a,b){this.a=a
this.$ti=b},
b6:function b6(a,b){this.a=a
this.$ti=b},
d7:function d7(a,b){this.a=a
this.$ti=b},
d4:function d4(){},
ay:function ay(a,b){this.a=a
this.$ti=b},
bc:function bc(a){this.a=a},
kf:function kf(){},
hK:function hK(){},
n:function n(){},
ac:function ac(){},
cY:function cY(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
bL:function bL(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
be:function be(a,b,c){this.a=a
this.b=b
this.$ti=c},
cw:function cw(a,b,c){this.a=a
this.b=b
this.$ti=c},
ec:function ec(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
aC:function aC(a,b,c){this.a=a
this.b=b
this.$ti=c},
d1:function d1(a,b,c){this.a=a
this.b=b
this.$ti=c},
d2:function d2(a,b){this.a=a
this.b=b},
aD:function aD(a,b,c){this.a=a
this.b=b
this.$ti=c},
bH:function bH(a,b,c){this.a=a
this.b=b
this.$ti=c},
et:function et(a,b){this.a=a
this.b=b},
cx:function cx(a){this.$ti=a},
dY:function dY(){},
cA:function cA(){},
dy:function dy(){},
ml(a){var s=A.mk(a)
if(s!=null)return s
return"minified:"+a},
mc(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.aU.b(a)},
r(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.aK(a)
return s},
cR(a){var s,r=$.lo
if(r==null)r=$.lo=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
en(a){var s,r,q,p
if(a instanceof A.k)return A.ab(A.b1(a),null)
s=J.bD(a)
if(s===B.a1||s===B.a3||t.ak.b(a)){r=B.w(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.ab(A.b1(a),null)},
lv(a){var s,r,q
if(a==null||typeof a=="number"||A.k0(a))return J.aK(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.b7)return a.i(0)
if(a instanceof A.dk)return a.d9(!0)
s=$.mG()
for(r=0;r<1;++r){q=s[r].hz(a)
if(q!=null)return q}return"Instance of '"+A.en(a)+"'"},
nD(a,b,c){var s,r,q,p
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(s=b,r="";s<c;s=q){q=s+500
p=q<c?q:c
r+=String.fromCharCode.apply(null,a.subarray(s,p))}return r},
bi(a){var s
if(0<=a){if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.a.D(s,10)|55296)>>>0,s&1023|56320)}}throw A.c(A.a9(a,0,1114111,null,null))},
bh(a){if(a.date===void 0)a.date=new Date(a.a)
return a.date},
lu(a){var s=A.bh(a).getFullYear()+0
return s},
ls(a){var s=A.bh(a).getMonth()+1
return s},
lp(a){var s=A.bh(a).getDate()+0
return s},
lq(a){var s=A.bh(a).getHours()+0
return s},
lr(a){var s=A.bh(a).getMinutes()+0
return s},
lt(a){var s=A.bh(a).getSeconds()+0
return s},
nB(a){var s=A.bh(a).getMilliseconds()+0
return s},
nC(a){var s=A.bh(a).getDay()+0
return B.a.bN(s+6,7)+1},
nA(a){var s=a.$thrownJsError
if(s==null)return null
return A.X(s)},
eo(a,b){var s
if(a.$thrownJsError==null){s=new Error()
A.L(a,s)
a.$thrownJsError=s
s.stack=b.i(0)}},
kS(a,b){var s,r="index",q=null
if(!A.kN(b))return new A.ah(!0,b,r,q)
s=J.cp(a)
if(b<0||b>=s)return A.e3(b,s,a,q,r)
return new A.bP(q,q,!0,b,r,"Value not in range")},
pw(a,b,c){if(a>c)return A.a9(a,0,c,"start",null)
if(b!=null)if(b<a||b>c)return A.a9(b,a,c,"end",null)
return new A.ah(!0,b,"end",null)},
c(a){return A.L(a,new Error())},
L(a,b){var s
if(a==null)a=new A.aE()
b.dartException=a
s=A.pU
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
pU(){return J.aK(this.dartException)},
w(a,b){throw A.L(a,b==null?new Error():b)},
E(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.w(A.oG(a,b,c),s)},
oG(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.cZ("'"+s+"': Cannot "+o+" "+l+k+n)},
Q(a){throw A.c(A.a3(a))},
aF(a){var s,r,q,p,o,n
a=A.pO(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.t([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.i5(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
i6(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
lE(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
kw(a,b){var s=b==null,r=s?null:b.method
return new A.e9(a,r,s?null:b.receiver)},
Z(a){if(a==null)return new A.hz(a)
if(a instanceof A.cy)return A.b2(a,a.a)
if(typeof a!=="object")return a
if("dartException" in a)return A.b2(a,a.dartException)
return A.pl(a)},
b2(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
pl(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.a.D(r,16)&8191)===10)switch(q){case 438:return A.b2(a,A.kw(A.r(s)+" (Error "+q+")",null))
case 445:case 5007:A.r(s)
return A.b2(a,new A.cP())}}if(a instanceof TypeError){p=$.mp()
o=$.mq()
n=$.mr()
m=$.ms()
l=$.mv()
k=$.mw()
j=$.mu()
$.mt()
i=$.my()
h=$.mx()
g=p.W(s)
if(g!=null)return A.b2(a,A.kw(s,g))
else{g=o.W(s)
if(g!=null){g.method="call"
return A.b2(a,A.kw(s,g))}else if(n.W(s)!=null||m.W(s)!=null||l.W(s)!=null||k.W(s)!=null||j.W(s)!=null||m.W(s)!=null||i.W(s)!=null||h.W(s)!=null)return A.b2(a,new A.cP())}return A.b2(a,new A.ex(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.cW()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.b2(a,new A.ah(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.cW()
return a},
X(a){var s
if(a instanceof A.cy)return a.b
if(a==null)return new A.dp(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.dp(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
mf(a){if(a==null)return J.a5(a)
if(typeof a=="object")return A.cR(a)
return J.a5(a)},
oQ(a,b,c,d,e,f){switch(b){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.c(A.n8("Unsupported number of arguments for wrapped closure"))},
bB(a,b){var s
if(a==null)return null
s=a.$identity
if(!!s)return s
s=A.pu(a,b)
a.$identity=s
return s},
pu(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.oQ)},
mY(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.hQ().constructor.prototype):Object.create(new A.cs(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.l7(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.mU(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.l7(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
mU(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.c("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.mR)}throw A.c("Error in functionType of tearoff")},
mV(a,b,c,d){var s=A.l3
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
l7(a,b,c,d){if(c)return A.mX(a,b,d)
return A.mV(b.length,d,a,b)},
mW(a,b,c,d){var s=A.l3,r=A.mS
switch(b?-1:a){case 0:throw A.c(new A.eq("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
mX(a,b,c){var s,r
if($.l1==null)$.l1=A.l0("interceptor")
if($.l2==null)$.l2=A.l0("receiver")
s=b.length
r=A.mW(s,c,a,b)
return r},
kR(a){return A.mY(a)},
mR(a,b){return A.dw(v.typeUniverse,A.b1(a.a),b)},
l3(a){return a.a},
mS(a){return a.b},
l0(a){var s,r,q,p=new A.cs("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.c(A.U("Field name "+a+" not found.",null))},
k7(a){return v.getIsolateTag(a)},
pW(a,b){var s=$.m
if(s===B.c)return a
return s.di(a,b)},
mi(){return v.G},
qu(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
pJ(a){var s,r,q,p,o,n=$.mb.$1(a),m=$.k6[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.kd[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=$.m4.$2(a,n)
if(q!=null){m=$.k6[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.kd[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.ke(s)
$.k6[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.kd[n]=s
return s}if(p==="-"){o=A.ke(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.mg(a,s)
if(p==="*")throw A.c(A.kD(n))
if(v.leafTags[n]===true){o=A.ke(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.mg(a,s)},
mg(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.kV(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
ke(a){return J.kV(a,!1,null,!!a.$ia7)},
pL(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.ke(s)
else return J.kV(s,c,null,null)},
pE(){if(!0===$.kT)return
$.kT=!0
A.pF()},
pF(){var s,r,q,p,o,n,m,l
$.k6=Object.create(null)
$.kd=Object.create(null)
A.pD()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.mh.$1(o)
if(n!=null){m=A.pL(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
pD(){var s,r,q,p,o,n,m=B.K()
m=A.cj(B.L,A.cj(B.M,A.cj(B.x,A.cj(B.x,A.cj(B.N,A.cj(B.O,A.cj(B.P(B.w),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.mb=new A.ka(p)
$.m4=new A.kb(o)
$.mh=new A.kc(n)},
cj(a,b){return a(b)||b},
pv(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
pO(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
T:function T(a,b){this.a=a
this.b=b},
dl:function dl(a,b){this.a=a
this.b=b},
dm:function dm(a,b){this.a=a
this.b=b},
cd:function cd(a,b){this.a=a
this.b=b},
eN:function eN(a,b){this.a=a
this.b=b},
cT:function cT(){},
i5:function i5(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
cP:function cP(){},
e9:function e9(a,b,c){this.a=a
this.b=b
this.c=c},
ex:function ex(a){this.a=a},
hz:function hz(a){this.a=a},
cy:function cy(a,b){this.a=a
this.b=b},
dp:function dp(a){this.a=a
this.b=null},
b7:function b7(){},
fa:function fa(){},
fb:function fb(){},
hW:function hW(){},
hQ:function hQ(){},
cs:function cs(a,b){this.a=a
this.b=b},
eq:function eq(a){this.a=a},
bb:function bb(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
hp:function hp(a){this.a=a},
hq:function hq(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
aA:function aA(a,b){this.a=a
this.$ti=b},
eb:function eb(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
bK:function bK(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
cF:function cF(a,b){this.a=a
this.$ti=b},
ea:function ea(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
ka:function ka(a){this.a=a},
kb:function kb(a){this.a=a},
kc:function kc(a){this.a=a},
dk:function dk(){},
eM:function eM(){},
pS(a){throw A.L(A.lk(a),new Error())},
J(){throw A.L(A.ns(""),new Error())},
mj(){throw A.L(A.nr(""),new Error())},
pT(){throw A.L(A.lk(""),new Error())},
nX(){var s=new A.iF("")
return s.b=s},
iF:function iF(a){this.a=a
this.b=null},
oD(a){return a},
eT(a,b,c){},
lm(a,b,c){var s
A.eT(a,b,c)
s=new DataView(a,b)
return s},
aj(a,b,c){A.eT(a,b,c)
c=B.a.P(a.byteLength-b,4)
return new Int32Array(a,b,c)},
ny(a,b,c){A.eT(a,b,c)
if(c==null)c=B.a.P(a.byteLength-b,4)
return new Uint32Array(a,b,c)},
nz(a){return new Uint8Array(a)},
ad(a,b,c){A.eT(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
aJ(a,b,c){if(a>>>0!==a||a>=c)throw A.c(A.kS(b,a))},
oE(a,b,c){var s
if(!(a>>>0!==a))if(b==null)s=a>c
else s=b>>>0!==b||a>b||b>c
else s=!0
if(s)throw A.c(A.pw(a,b,c))
if(b==null)return c
return b},
bN:function bN(){},
bM:function bM(){},
cN:function cN(){},
eS:function eS(a){this.a=a},
cL:function cL(){},
bO:function bO(){},
cM:function cM(){},
a8:function a8(){},
ee:function ee(){},
ef:function ef(){},
eg:function eg(){},
eh:function eh(){},
ei:function ei(){},
ej:function ej(){},
ek:function ek(){},
cO:function cO(){},
bg:function bg(){},
df:function df(){},
dg:function dg(){},
dh:function dh(){},
di:function di(){},
kz(a,b){var s=b.c
return s==null?b.c=A.du(a,"v",[b.x]):s},
lx(a){var s=a.w
if(s===6||s===7)return A.lx(a.x)
return s===11||s===12},
nH(a){return a.as},
ax(a){return A.jP(v.typeUniverse,a,!1)},
bz(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.bz(a1,s,a3,a4)
if(r===s)return a2
return A.lN(a1,r,!0)
case 7:s=a2.x
r=A.bz(a1,s,a3,a4)
if(r===s)return a2
return A.lM(a1,r,!0)
case 8:q=a2.y
p=A.ci(a1,q,a3,a4)
if(p===q)return a2
return A.du(a1,a2.x,p)
case 9:o=a2.x
n=A.bz(a1,o,a3,a4)
m=a2.y
l=A.ci(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.kH(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.ci(a1,j,a3,a4)
if(i===j)return a2
return A.lO(a1,k,i)
case 11:h=a2.x
g=A.bz(a1,h,a3,a4)
f=a2.y
e=A.ph(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.lL(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.ci(a1,d,a3,a4)
o=a2.x
n=A.bz(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.kI(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.c(A.dH("Attempted to substitute unexpected RTI kind "+a0))}},
ci(a,b,c,d){var s,r,q,p,o=b.length,n=A.jT(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.bz(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
pi(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.jT(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.bz(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
ph(a,b,c,d){var s,r=b.a,q=A.ci(a,r,c,d),p=b.b,o=A.ci(a,p,c,d),n=b.c,m=A.pi(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.eF()
s.a=q
s.b=o
s.c=m
return s},
t(a,b){a[v.arrayRti]=b
return a},
m8(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.pC(s)
return a.$S()}return null},
pG(a,b){var s
if(A.lx(b))if(a instanceof A.b7){s=A.m8(a)
if(s!=null)return s}return A.b1(a)},
b1(a){if(a instanceof A.k)return A.B(a)
if(Array.isArray(a))return A.av(a)
return A.kK(J.bD(a))},
av(a){var s=a[v.arrayRti],r=t.gn
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
B(a){var s=a.$ti
return s!=null?s:A.kK(a)},
kK(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.oO(a,s)},
oO(a,b){var s=a instanceof A.b7?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.oj(v.typeUniverse,s.name)
b.$ccache=r
return r},
pC(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.jP(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
pB(a){return A.bC(A.B(a))},
kQ(a){var s
if(a instanceof A.dk)return A.py(a.$r,a.d_())
s=a instanceof A.b7?A.m8(a):null
if(s!=null)return s
if(t.dm.b(a))return J.mM(a).a
if(Array.isArray(a))return A.av(a)
return A.b1(a)},
bC(a){var s=a.r
return s==null?a.r=new A.jO(a):s},
py(a,b){var s,r,q=b,p=q.length
if(p===0)return t.bQ
s=A.dw(v.typeUniverse,A.kQ(q[0]),"@<0>")
for(r=1;r<p;++r)s=A.lQ(v.typeUniverse,s,A.kQ(q[r]))
return A.dw(v.typeUniverse,s,a)},
ao(a){return A.bC(A.jP(v.typeUniverse,a,!1))},
oN(a){var s=this
s.b=A.pf(s)
return s.b(a)},
pf(a){var s,r,q,p
if(a===t.K)return A.oW
if(A.bF(a))return A.p_
s=a.w
if(s===6)return A.oL
if(s===1)return A.m0
if(s===7)return A.oR
r=A.pe(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.bF)){a.f="$i"+q
if(q==="p")return A.oU
if(a===t.m)return A.oT
return A.oZ}}else if(s===10){p=A.pv(a.x,a.y)
return p==null?A.m0:p}return A.oJ},
pe(a){if(a.w===8){if(a===t.S)return A.kN
if(a===t.i||a===t.o)return A.oV
if(a===t.N)return A.oY
if(a===t.y)return A.k0}return null},
oM(a){var s=this,r=A.oI
if(A.bF(s))r=A.ou
else if(s===t.K)r=A.os
else if(A.cl(s)){r=A.oK
if(s===t.I)r=A.op
else if(s===t.dk)r=A.ot
else if(s===t.a6)r=A.oo
else if(s===t.cg)r=A.or
else if(s===t.cD)r=A.lU
else if(s===t.A)r=A.lV}else if(s===t.S)r=A.an
else if(s===t.N)r=A.dz
else if(s===t.y)r=A.bw
else if(s===t.o)r=A.oq
else if(s===t.i)r=A.bx
else if(s===t.m)r=A.W
s.a=r
return s.a(a)},
oJ(a){var s=this
if(a==null)return A.cl(s)
return A.pI(v.typeUniverse,A.pG(a,s),s)},
oL(a){if(a==null)return!0
return this.x.b(a)},
oZ(a){var s,r=this
if(a==null)return A.cl(r)
s=r.f
if(a instanceof A.k)return!!a[s]
return!!J.bD(a)[s]},
oU(a){var s,r=this
if(a==null)return A.cl(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.k)return!!a[s]
return!!J.bD(a)[s]},
oT(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.k)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
m_(a){if(typeof a=="object"){if(a instanceof A.k)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
oI(a){var s=this
if(a==null){if(A.cl(s))return a}else if(s.b(a))return a
throw A.L(A.lW(a,s),new Error())},
oK(a){var s=this
if(a==null||s.b(a))return a
throw A.L(A.lW(a,s),new Error())},
lW(a,b){return new A.ds("TypeError: "+A.lH(a,A.ab(b,null)))},
lH(a,b){return A.h6(a)+": type '"+A.ab(A.kQ(a),null)+"' is not a subtype of type '"+b+"'"},
ag(a,b){return new A.ds("TypeError: "+A.lH(a,b))},
oR(a){var s=this
return s.x.b(a)||A.kz(v.typeUniverse,s).b(a)},
oW(a){return a!=null},
os(a){if(a!=null)return a
throw A.L(A.ag(a,"Object"),new Error())},
p_(a){return!0},
ou(a){return a},
m0(a){return!1},
k0(a){return!0===a||!1===a},
bw(a){if(!0===a)return!0
if(!1===a)return!1
throw A.L(A.ag(a,"bool"),new Error())},
oo(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.L(A.ag(a,"bool?"),new Error())},
bx(a){if(typeof a=="number")return a
throw A.L(A.ag(a,"double"),new Error())},
lU(a){if(typeof a=="number")return a
if(a==null)return a
throw A.L(A.ag(a,"double?"),new Error())},
kN(a){return typeof a=="number"&&Math.floor(a)===a},
an(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.L(A.ag(a,"int"),new Error())},
op(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.L(A.ag(a,"int?"),new Error())},
oV(a){return typeof a=="number"},
oq(a){if(typeof a=="number")return a
throw A.L(A.ag(a,"num"),new Error())},
or(a){if(typeof a=="number")return a
if(a==null)return a
throw A.L(A.ag(a,"num?"),new Error())},
oY(a){return typeof a=="string"},
dz(a){if(typeof a=="string")return a
throw A.L(A.ag(a,"String"),new Error())},
ot(a){if(typeof a=="string")return a
if(a==null)return a
throw A.L(A.ag(a,"String?"),new Error())},
W(a){if(A.m_(a))return a
throw A.L(A.ag(a,"JSObject"),new Error())},
lV(a){if(a==null)return a
if(A.m_(a))return a
throw A.L(A.ag(a,"JSObject?"),new Error())},
m1(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.ab(a[q],b)
return s},
p8(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.m1(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.ab(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
lY(a1,a2,a3){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=", ",a0=null
if(a3!=null){s=a3.length
if(a2==null)a2=A.t([],t.s)
else a0=a2.length
r=a2.length
for(q=s;q>0;--q)a2.push("T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a){o=o+n+a2[a2.length-1-q]
m=a3[q]
l=m.w
if(!(l===2||l===3||l===4||l===5||m===p))o+=" extends "+A.ab(m,a2)}o+=">"}else o=""
p=a1.x
k=a1.y
j=k.a
i=j.length
h=k.b
g=h.length
f=k.c
e=f.length
d=A.ab(p,a2)
for(c="",b="",q=0;q<i;++q,b=a)c+=b+A.ab(j[q],a2)
if(g>0){c+=b+"["
for(b="",q=0;q<g;++q,b=a)c+=b+A.ab(h[q],a2)
c+="]"}if(e>0){c+=b+"{"
for(b="",q=0;q<e;q+=3,b=a){c+=b
if(f[q+1])c+="required "
c+=A.ab(f[q+2],a2)+" "+f[q]}c+="}"}if(a0!=null){a2.toString
a2.length=a0}return o+"("+c+") => "+d},
ab(a,b){var s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){s=a.x
r=A.ab(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(m===7)return"FutureOr<"+A.ab(a.x,b)+">"
if(m===8){p=A.pk(a.x)
o=a.y
return o.length>0?p+("<"+A.m1(o,b)+">"):p}if(m===10)return A.p8(a,b)
if(m===11)return A.lY(a,b,null)
if(m===12)return A.lY(a.x,b,a.y)
if(m===13){n=a.x
return b[b.length-1-n]}return"?"},
pk(a){var s=A.mk(a)
if(s!=null)return s
return"minified:"+a},
ok(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
oj(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.jP(a,b,!1)
else if(typeof m=="number"){s=m
r=A.dv(a,5,"#")
q=A.jT(s)
for(p=0;p<s;++p)q[p]=r
o=A.du(a,b,q)
n[b]=o
return o}else return m},
oi(a,b){return A.lS(a.tR,b)},
oh(a,b){return A.lS(a.eT,b)},
jP(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.lP(a,null,b,!1)
r.set(b,s)
return s},
dw(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.lP(a,b,c,!0)
q.set(c,r)
return r},
lQ(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.kH(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
lP(a,b,c,d){return A.o9(A.o3(a,b,c,d))},
b_(a,b){b.a=A.oM
b.b=A.oN
return b},
dv(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.ak(null,null)
s.w=b
s.as=c
r=A.b_(a,s)
a.eC.set(c,r)
return r},
lN(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.of(a,b,r,c)
a.eC.set(r,s)
return s},
of(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.bF(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.cl(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.ak(null,null)
q.w=6
q.x=b
q.as=c
return A.b_(a,q)},
lM(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.od(a,b,r,c)
a.eC.set(r,s)
return s},
od(a,b,c,d){var s,r
if(d){s=b.w
if(A.bF(b)||b===t.K)return b
else if(s===1)return A.du(a,"v",[b])
else if(b===t.P||b===t.T)return t.eH}r=new A.ak(null,null)
r.w=7
r.x=b
r.as=c
return A.b_(a,r)},
og(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.ak(null,null)
s.w=13
s.x=b
s.as=q
r=A.b_(a,s)
a.eC.set(q,r)
return r},
dt(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
oc(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
du(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.dt(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.ak(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.b_(a,r)
a.eC.set(p,q)
return q},
kH(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.dt(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.ak(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.b_(a,o)
a.eC.set(q,n)
return n},
lO(a,b,c){var s,r,q="+"+(b+"("+A.dt(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.ak(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.b_(a,s)
a.eC.set(q,r)
return r},
lL(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.dt(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.dt(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.oc(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.ak(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.b_(a,p)
a.eC.set(r,o)
return o},
kI(a,b,c,d){var s,r=b.as+("<"+A.dt(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.oe(a,b,c,r,d)
a.eC.set(r,s)
return s},
oe(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.jT(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.bz(a,b,r,0)
m=A.ci(a,c,r,0)
return A.kI(a,n,m,c!==m)}}l=new A.ak(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.b_(a,l)},
o3(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
o9(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.o5(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.lJ(a,r,l,k,!1)
else if(q===46)r=A.lJ(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.bs(a.u,a.e,k.pop()))
break
case 94:k.push(A.og(a.u,k.pop()))
break
case 35:k.push(A.dv(a.u,5,"#"))
break
case 64:k.push(A.dv(a.u,2,"@"))
break
case 126:k.push(A.dv(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.o7(a,k)
break
case 38:A.o6(a,k)
break
case 63:p=a.u
k.push(A.lN(p,A.bs(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.lM(p,A.bs(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.o4(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.lK(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.oa(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.bs(a.u,a.e,m)},
o5(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
lJ(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.ok(s,o.x)[p]
if(n==null)A.w('No "'+p+'" in "'+A.nH(o)+'"')
d.push(A.dw(s,o,n))}else d.push(p)
return m},
o7(a,b){var s,r=a.u,q=A.lI(a,b),p=b.pop()
if(typeof p=="string")b.push(A.du(r,p,q))
else{s=A.bs(r,a.e,p)
switch(s.w){case 11:b.push(A.kI(r,s,q,a.n))
break
default:b.push(A.kH(r,s,q))
break}}},
o4(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.lI(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.bs(p,a.e,o)
q=new A.eF()
q.a=s
q.b=n
q.c=m
b.push(A.lL(p,r,q))
return
case-4:b.push(A.lO(p,b.pop(),s))
return
default:throw A.c(A.dH("Unexpected state under `()`: "+A.r(o)))}},
o6(a,b){var s=b.pop()
if(0===s){b.push(A.dv(a.u,1,"0&"))
return}if(1===s){b.push(A.dv(a.u,4,"1&"))
return}throw A.c(A.dH("Unexpected extended operation "+A.r(s)))},
lI(a,b){var s=b.splice(a.p)
A.lK(a.u,a.e,s)
a.p=b.pop()
return s},
bs(a,b,c){if(typeof c=="string")return A.du(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.o8(a,b,c)}else return c},
lK(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.bs(a,b,c[s])},
oa(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.bs(a,b,c[s])},
o8(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.c(A.dH("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.c(A.dH("Bad index "+c+" for "+b.i(0)))},
pI(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.O(a,b,null,c,null)
r.set(c,s)}return s},
O(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.bF(d))return!0
s=b.w
if(s===4)return!0
if(A.bF(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.O(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.O(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.O(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.O(a,b.x,c,d,e))return!1
return A.O(a,A.kz(a,b),c,d,e)}if(s===6)return A.O(a,p,c,d,e)&&A.O(a,b.x,c,d,e)
if(q===7){if(A.O(a,b,c,d.x,e))return!0
return A.O(a,b,c,A.kz(a,d),e)}if(q===6)return A.O(a,b,c,p,e)||A.O(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.b8)return!0
o=s===10
if(o&&d===t.gT)return!0
if(q===12){if(b===t.g)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.O(a,j,c,i,e)||!A.O(a,i,e,j,c))return!1}return A.lZ(a,b.x,c,d.x,e)}if(q===11){if(b===t.g)return!0
if(p)return!1
return A.lZ(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.oS(a,b,c,d,e)}if(o&&q===10)return A.oX(a,b,c,d,e)
return!1},
lZ(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.O(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.O(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.O(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.O(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.O(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
oS(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.dw(a,b,r[o])
return A.lT(a,p,null,c,d.y,e)}return A.lT(a,b.y,null,c,d.y,e)},
lT(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.O(a,b[s],d,e[s],f))return!1
return!0},
oX(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.O(a,r[s],c,q[s],e))return!1
return!0},
cl(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.bF(a))if(s!==6)r=s===7&&A.cl(a.x)
return r},
bF(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
lS(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
jT(a){return a>0?new Array(a):v.typeUniverse.sEA},
ak:function ak(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
eF:function eF(){this.c=this.b=this.a=null},
jO:function jO(a){this.a=a},
eD:function eD(){},
ds:function ds(a){this.a=a},
nT(){var s,r,q
if(self.scheduleImmediate!=null)return A.pm()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.bB(new A.iA(s),1)).observe(r,{childList:true})
return new A.iz(s,r,q)}else if(self.setImmediate!=null)return A.pn()
return A.po()},
nU(a){self.scheduleImmediate(A.bB(new A.iB(a),0))},
nV(a){self.setImmediate(A.bB(new A.iC(a),0))},
nW(a){A.ob(0,a)},
ob(a,b){var s=new A.jM()
s.e8(a,b)
return s},
h(a){return new A.d3(new A.j($.m,a.h("j<0>")),a.h("d3<0>"))},
f(a,b){a.$2(0,null)
b.b=!0
return b.a},
b(a,b){A.ov(a,b)},
e(a,b){b.B(a)},
d(a,b){b.ad(A.Z(a),A.X(a))},
ov(a,b){var s,r,q=new A.jW(b),p=new A.jX(b)
if(a instanceof A.j)a.d8(q,p,t.z)
else{s=t.z
if(a instanceof A.j)a.aj(q,p,s)
else{r=new A.j($.m,t.eI)
r.a=8
r.c=a
r.d8(q,p,s)}}},
i(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.m
return r.bg(r,new A.k2(s),t.H,t.S,t.z)},
cq(a){var s
if(t.C.b(a)){s=a.ga8()
if(s!=null)return s}return B.i},
e1(a,b){var s,r,q,p,o,n,m,l=null
try{l=a.$0()}catch(q){s=A.Z(q)
r=A.X(q)
p=new A.j($.m,b.h("j<0>"))
o=s
n=r
m=A.eV(o,n)
if(m==null)o=new A.I(o,n==null?A.cq(o):n)
else o=m
p.a2(o)
return p}return b.h("v<0>").b(l)?l:A.cb(l,b)},
he(a,b){var s=a==null?b.a(a):a,r=new A.j($.m,b.h("j<0>"))
r.aQ(s)
return r},
le(a,b){var s,r,q,p,o,n,m,l,k,j,i={},h=null,g=!1,f=new A.j($.m,b.h("j<p<0>>"))
i.a=null
i.b=0
i.c=i.d=null
s=new A.hg(i,h,g,f)
try{for(n=J.ap(a),m=t.P;n.k();){r=n.gl()
q=i.b
r.aj(new A.hf(i,q,f,b,h,g),s,m);++i.b}n=i.b
if(n===0){n=f
n.aR(A.t([],b.h("o<0>")))
return n}i.a=A.hr(n,null,!1,b.h("0?"))}catch(l){p=A.Z(l)
o=A.X(l)
if(i.b===0||g){n=f
m=p
k=o
j=A.eV(m,k)
if(j==null)m=new A.I(m,k==null?A.cq(m):k)
else m=j
n.a2(m)
return n}else{i.d=p
i.c=o}}return f},
ks(a,b,c,d){var s=new A.h9(d,null,b,c),r=$.m,q=new A.j(r,c.h("j<0>"))
if(r!==B.c)s=r.bg(r,s,c.h("0/"),t.K,t.l)
a.aP(new A.au(q,2,null,s,a.$ti.h("@<1>").M(c).h("au<1,2>")))
return q},
ne(a,b){var s,r,q,p=A.t([],b.h("o<db<0>>"))
for(s=a.length,r=b.h("db<0>"),q=0;q<a.length;a.length===s||(0,A.Q)(a),++q)p.push(new A.db(a[q],r))
if(p.length===0)return A.he(A.t([],b.h("o<0>")),b.h("p<0>"))
s=new A.j($.m,b.h("j<p<0>>"))
A.o0(p,new A.ha(new A.D(s,b.h("D<p<0>>")),p,b))
return s},
p2(a){return a!=null},
o0(a,b){var s,r={},q=r.a=r.b=0,p=new A.j8(r,a,b)
for(s=a.length;q<a.length;a.length===s||(0,A.Q)(a),++q)a[q].f2(p)},
eV(a,b){var s,r,q,p=$.m
if(p===B.c)return null
s=p.ej(p,a,b)
if(s==null)return null
r=s.a
q=s.b
if(t.C.b(r))A.eo(r,q)
return s},
kL(a,b){var s
if($.m!==B.c){s=A.eV(a,b)
if(s!=null)return s}if(b==null)if(t.C.b(a)){b=a.ga8()
if(b==null){A.eo(a,B.i)
b=B.i}}else b=B.i
else if(t.C.b(a))A.eo(a,b)
return new A.I(a,b)},
o_(a,b,c){var s=new A.j(b,c.h("j<0>"))
s.a=8
s.c=a
return s},
cb(a,b){var s=new A.j($.m,b.h("j<0>"))
s.a=8
s.c=a
return s},
je(a,b,c){var s,r,q,p,o={},n=o.a=a
while(s=n.a,(s&4)!==0){n=n.c
o.a=n}if(n===b){s=A.lB()
b.a2(new A.I(new A.ah(!0,n,null,"Cannot complete a future with itself"),s))
return}r=b.a&1
s=n.a=s|r
if((s&24)===0){q=b.c
b.a=b.a&1|4
b.c=n
n.d3(q)
return}if(!c)if(b.c==null)n=(s&16)===0||r!==0
else n=!1
else n=!0
if(n){q=b.aV()
b.bc(o.a)
A.bq(b,q)
return}b.a^=2
p=b.b
p.aC(p,new A.jf(o,b))},
bq(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g={},f=g.a=a
for(;;){s={}
r=f.a
q=(r&16)===0
p=!q
if(b==null){if(p&&(r&1)===0){r=f.c
f=f.b
f.Z(f,r.a,r.b)}return}s.a=b
o=b.a
for(f=b;o!=null;f=o,o=n){f.a=null
A.bq(g.a,f)
s.a=o
n=o.a}r=g.a
m=r.c
s.b=p
s.c=m
if(q){l=f.c
l=(l&1)!==0||(l&15)===8}else l=!0
if(l){k=f.b.b
if(p&&r.b.ax!=k.ax){f=r.b
f.Z(f,m.a,m.b)
return}j=$.m
if(j!==k)$.m=k
else j=null
f=f.c
if((f&15)===8)new A.jj(s,g,p).$0()
else if(q){if((f&1)!==0)new A.ji(s,m).$0()}else if((f&2)!==0)new A.jh(g,s).$0()
if(j!=null)$.m=j
f=s.c
if(f instanceof A.j){r=s.a.$ti
r=r.h("v<2>").b(f)||!r.y[1].b(f)}else r=!1
if(r){i=s.a.b
if((f.a&24)!==0){h=i.c
i.c=null
b=i.bh(h)
i.a=f.a&30|i.a&1
i.c=f.c
g.a=f
continue}else A.je(f,i,!0)
return}}i=s.a.b
h=i.c
i.c=null
b=i.bh(h)
f=s.b
r=s.c
if(!f){i.a=8
i.c=r}else{i.a=i.a&1|16
i.c=r}g.a=i
f=i}},
p9(a,b){if(t.R.b(a))return b.bg(b,a,t.z,t.K,t.l)
if(t.E.b(a))return b.aU(b,a,t.z,t.K)
throw A.c(A.b4(a,"onError",u.c))},
p1(){var s,r
for(s=$.ch;s!=null;s=$.ch){$.dB=null
r=s.b
$.ch=r
if(r==null)$.dA=null
s.a.$0()}},
pg(){$.kM=!0
try{A.p1()}finally{$.dB=null
$.kM=!1
if($.ch!=null)$.kX().$1(A.m6())}},
m2(a){var s=new A.ey(a),r=$.dA
if(r==null){$.ch=$.dA=s
if(!$.kM)$.kX().$1(A.m6())}else $.dA=r.b=s},
pd(a){var s,r,q,p=$.ch
if(p==null){A.m2(a)
$.dB=$.dA
return}s=new A.ey(a)
r=$.dB
if(r==null){s.b=p
$.ch=$.dB=s}else{q=r.b
s.b=q
$.dB=r.b=s
if(q==null)$.dA=s}},
pR(a){var s=$.m
if(B.c===s){A.kO(B.c,a)
return}if(s.y==null&&s.ax==null){A.kO(s,s.aA(s,a,t.H))
return}s.aC(s,s.cd(a))},
q7(a){return new A.bu(A.eX(a,"stream",t.K))},
kP(a){var s,r,q,p
if(a==null)return
try{a.$0()}catch(q){s=A.Z(q)
r=A.X(q)
p=$.m
p.Z(p,s,r)}},
kF(a,b,c){var s=b==null?A.pq():b
return a.aU(a,s,t.H,c)},
lF(a,b){if(b==null)b=A.pr()
if(t.da.b(b))return a.bg(a,b,t.z,t.K,t.l)
if(t.d5.b(b))return a.aU(a,b,t.z,t.K)
throw A.c(A.U("handleError callback must take either an Object (the error), or both an Object (the error) and a StackTrace.",null))},
p3(a){},
p5(a,b){var s=$.m
s.Z(s,a,b)},
p4(){},
oC(a,b,c){var s=a.p()
if(s!==$.cn())s.J(new A.jY(b,c))
else b.ar(c)},
pQ(a,b,c){return A.pc(a,null,b,c)},
pc(a,b,c,d){var s=$.m,r=s.en(s,c,b)
return r.aW(r,a,d)},
nS(){return new A.c0(B.c)},
pb(a,b){A.pd(new A.k1(a,b))},
kO(a,b){if(B.c!==a)b=a.ax!=null?a.cd(b):a.fa(b,t.H)
A.m2(b)},
pa(a,b,c){var s=b.x,r=b.a,q=new A.c0(B.c),p=s==null?null:new A.jV(B.c,s),o=r==null?null:new A.jU(B.c,r),n=p==null,m=n?a.y:p,l=o==null,k=l?a.ax:o
q=q.a=new A.aW(a,q,a.c,a.d,a.e,a.f,a.r,a.w,a.x,m,a.z,a.Q,a.as,a.at,k,a.ay)
if(!n)p.a=q
if(!l)o.a=q
return q},
iA:function iA(a){this.a=a},
iz:function iz(a,b,c){this.a=a
this.b=b
this.c=c},
iB:function iB(a){this.a=a},
iC:function iC(a){this.a=a},
jM:function jM(){},
jN:function jN(a,b){this.a=a
this.b=b},
d3:function d3(a,b){this.a=a
this.b=!1
this.$ti=b},
jW:function jW(a){this.a=a},
jX:function jX(a){this.a=a},
k2:function k2(a){this.a=a},
I:function I(a,b){this.a=a
this.b=b},
hg:function hg(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
hf:function hf(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
h9:function h9(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ha:function ha(a,b,c){this.a=a
this.b=b
this.c=c},
cQ:function cQ(a,b){this.c=a
this.d=b},
db:function db(a,b){var _=this
_.a=a
_.c=_.b=null
_.$ti=b},
j9:function j9(a,b){this.a=a
this.b=b},
ja:function ja(a,b){this.a=a
this.b=b},
j8:function j8(a,b,c){this.a=a
this.b=b
this.c=c},
c3:function c3(){},
at:function at(a,b){this.a=a
this.$ti=b},
D:function D(a,b){this.a=a
this.$ti=b},
au:function au(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
j:function j(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
jb:function jb(a,b){this.a=a
this.b=b},
jg:function jg(a,b){this.a=a
this.b=b},
jf:function jf(a,b){this.a=a
this.b=b},
jd:function jd(a,b){this.a=a
this.b=b},
jc:function jc(a,b){this.a=a
this.b=b},
jj:function jj(a,b,c){this.a=a
this.b=b
this.c=c},
jk:function jk(a,b){this.a=a
this.b=b},
jl:function jl(a){this.a=a},
ji:function ji(a,b){this.a=a
this.b=b},
jh:function jh(a,b){this.a=a
this.b=b},
ey:function ey(a){this.a=a
this.b=null},
N:function N(){},
hT:function hT(a,b){this.a=a
this.b=b},
hU:function hU(a,b){this.a=a
this.b=b},
hR:function hR(a){this.a=a},
hS:function hS(a,b,c){this.a=a
this.b=b
this.c=c},
bt:function bt(){},
jI:function jI(a){this.a=a},
jH:function jH(a){this.a=a},
eR:function eR(){},
ez:function ez(){},
c1:function c1(){},
ce:function ce(a,b,c,d,e){var _=this
_.a=null
_.b=0
_.c=null
_.d=a
_.e=b
_.f=c
_.r=d
_.$ti=e},
c6:function c6(a,b){this.a=a
this.$ti=b},
c7:function c7(a,b,c,d,e,f,g){var _=this
_.w=a
_.a=b
_.b=c
_.c=d
_.d=e
_.e=f
_.r=_.f=null
_.$ti=g},
aa:function aa(){},
iE:function iE(a,b,c){this.a=a
this.b=b
this.c=c},
iD:function iD(a){this.a=a},
dq:function dq(){},
eC:function eC(){},
aY:function aY(a){this.b=a
this.a=null},
d5:function d5(a,b){this.b=a
this.c=b
this.a=null},
j0:function j0(){},
dj:function dj(){this.a=0
this.c=this.b=null},
jA:function jA(a,b){this.a=a
this.b=b},
bu:function bu(a){this.a=null
this.b=a
this.c=!1},
aH:function aH(a,b){this.b=a
this.$ti=b},
jy:function jy(a,b){this.a=a
this.b=b},
de:function de(a,b,c,d,e){var _=this
_.a=null
_.b=0
_.c=null
_.d=a
_.e=b
_.f=c
_.r=d
_.$ti=e},
jY:function jY(a,b){this.a=a
this.b=b},
d9:function d9(){},
ca:function ca(a,b,c,d,e,f,g){var _=this
_.w=a
_.x=null
_.a=b
_.b=c
_.c=d
_.d=e
_.e=f
_.r=_.f=null
_.$ti=g},
br:function br(a,b,c){this.b=a
this.a=b
this.$ti=c},
jV:function jV(a,b){this.a=a
this.b=b},
jU:function jU(a,b){this.a=a
this.b=b},
aW:function aW(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m
_.at=n
_.ax=o
_.ay=p},
ix:function ix(a,b,c){this.a=a
this.b=b
this.c=c},
iw:function iw(a,b){this.a=a
this.b=b},
iy:function iy(a,b,c){this.a=a
this.b=b
this.c=c},
c0:function c0(a){this.a=a},
k1:function k1(a,b){this.a=a
this.b=b},
iv:function iv(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.as=m},
nt(a,b){return new A.bb(a.h("@<0>").M(b).h("bb<1,2>"))},
aB(a,b){return new A.bb(a.h("@<0>").M(b).h("bb<1,2>"))},
cG(a){return new A.dd(a.h("dd<0>"))},
kG(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
o2(a,b,c){var s=new A.cc(a,b,c.h("cc<0>"))
s.c=a.e
return s},
ll(a){var s,r
if(A.kU(a))return"{...}"
s=new A.cX("")
try{r={}
$.bA.push(a)
s.a+="{"
r.a=!0
a.cf(0,new A.hu(r,s))
s.a+="}"}finally{$.bA.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
kx(a){return new A.cH(A.hr(A.nu(null),null,!1,a.h("0?")),a.h("cH<0>"))},
nu(a){return 8},
dd:function dd(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
jx:function jx(a){this.a=a
this.c=this.b=null},
cc:function cc(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
bd:function bd(a){var _=this
_.b=_.a=0
_.c=null
_.$ti=a},
eJ:function eJ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=null
_.d=c
_.e=!1
_.$ti=d},
V:function V(){},
q:function q(){},
cJ:function cJ(){},
ht:function ht(a){this.a=a},
hu:function hu(a,b){this.a=a
this.b=b},
cH:function cH(a,b){var _=this
_.a=a
_.d=_.c=_.b=0
_.$ti=b},
eK:function eK(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=null
_.$ti=e},
bR:function bR(){},
dn:function dn(){},
om(a,b,c){var s,r,q,p=c-b
if(p<=4096)s=$.mC()
else s=new Uint8Array(p)
for(r=0;r<p;++r){q=a[b+r]
if((q&255)!==q)q=255
s[r]=q}return s},
ol(a,b,c,d){var s=a?$.mB():$.mA()
if(s==null)return null
if(0===c&&d===b.length)return A.lR(s,b)
return A.lR(s,b.subarray(c,d))},
lR(a,b){var s,r
try{s=a.decode(b)
return s}catch(r){}return null},
on(a){switch(a){case 65:return"Missing extension byte"
case 67:return"Unexpected extension byte"
case 69:return"Invalid UTF-8 byte"
case 71:return"Overlong encoding"
case 73:return"Out of unicode range"
case 75:return"Encoded surrogate"
case 77:return"Unfinished UTF-8 octet sequence"
default:return""}},
jR:function jR(){},
jQ:function jQ(){},
dO:function dO(){},
dQ:function dQ(){},
h4:function h4(){},
i7:function i7(){},
i8:function i8(){},
jS:function jS(a){this.b=0
this.c=a},
cf:function cf(a){this.a=a
this.b=16
this.c=0},
lb(a){},
j7(a,b){var s=$.mz()
s=s==null?null:new s(A.bB(A.pW(a,b),1))
return new A.eE(s,b.h("eE<0>"))},
n6(a,b){a=A.L(a,new Error())
a.stack=b.i(0)
throw a},
hr(a,b,c,d){var s,r=c?J.lj(a,d):J.li(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
nw(a,b,c){var s,r,q=A.t([],c.h("o<0>"))
for(s=a.length,r=0;r<a.length;a.length===s||(0,A.Q)(a),++r)q.push(a[r])
q.$flags=1
return q},
cI(a,b){var s,r=A.t([],b.h("o<0>"))
for(s=J.ap(a);s.k();)r.push(s.gl())
return r},
nJ(a,b,c){var s,r
A.ae(b,"start")
s=c-b
if(s<0)throw A.c(A.a9(c,b,null,"end",null))
if(s===0)return""
r=A.nK(a,b,c)
return r},
nK(a,b,c){var s=a.length
if(b>=s)return""
return A.nD(a,b,c==null||c>s?s:c)},
lC(a,b,c){var s=J.ap(b)
if(!s.k())return a
if(c.length===0){do a+=A.r(s.gl())
while(s.k())}else{a+=A.r(s.gl())
while(s.k())a=a+c+A.r(s.gl())}return a},
lB(){return A.X(new Error())},
n2(a){var s=Math.abs(a),r=a<0?"-":""
if(s>=1000)return""+a
if(s>=100)return r+"0"+s
if(s>=10)return r+"00"+s
return r+"000"+s},
l8(a){if(a>=100)return""+a
if(a>=10)return"0"+a
return"00"+a},
dW(a){if(a>=10)return""+a
return"0"+a},
l9(a){return new A.dX(a)},
la(a,b){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw A.c(A.b4(b,"name","No enum value with that name"))},
h6(a){if(typeof a=="number"||A.k0(a)||a==null)return J.aK(a)
if(typeof a=="string")return JSON.stringify(a)
return A.lv(a)},
n7(a,b){A.eX(a,"error",t.K)
A.eX(b,"stackTrace",t.l)
A.n6(a,b)},
dH(a){return new A.dG(a)},
U(a,b){return new A.ah(!1,null,b,a)},
b4(a,b,c){return new A.ah(!0,a,b,c)},
eZ(a,b){return a},
lw(a){var s=null
return new A.bP(s,s,!1,s,s,a)},
a9(a,b,c,d,e){return new A.bP(b,c,!0,a,d,"Invalid value")},
bQ(a,b,c){if(0>a||a>c)throw A.c(A.a9(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.c(A.a9(b,a,c,"end",null))
return b}return c},
ae(a,b){if(a<0)throw A.c(A.a9(a,0,null,b,null))
return a},
lg(a,b){var s=b.b
return new A.cB(s,!0,a,null,"Index out of range")},
e3(a,b,c,d,e){return new A.cB(b,!0,a,e,"Index out of range")},
bX(a){return new A.cZ(a)},
kD(a){return new A.ew(a)},
x(a){return new A.ar(a)},
a3(a){return new A.dP(a)},
n8(a){return new A.j4(a)},
nd(a,b,c){return new A.h8(a,b,c)},
nj(a,b,c){var s,r
if(A.kU(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.t([],t.s)
$.bA.push(a)
try{A.p0(a,s)}finally{$.bA.pop()}r=A.lC(b,s,", ")+c
return r.charCodeAt(0)==0?r:r},
hm(a,b,c){var s,r
if(A.kU(a))return b+"..."+c
s=new A.cX(b)
$.bA.push(a)
try{r=s
r.a=A.lC(r.a,a,", ")}finally{$.bA.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
p0(a,b){var s,r,q,p,o,n,m,l=a.gu(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.k())return
s=A.r(l.gl())
b.push(s)
k+=s.length+2;++j}if(!l.k()){if(j<=5)return
r=b.pop()
q=b.pop()}else{p=l.gl();++j
if(!l.k()){if(j<=4){b.push(A.r(p))
return}r=A.r(p)
q=b.pop()
k+=r.length+2}else{o=l.gl();++j
for(;l.k();p=o,o=n){n=l.gl();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
k-=b.pop().length+2;--j}b.push("...")
return}}q=A.r(p)
r=A.r(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)b.push(m)
b.push(q)
b.push(r)},
ky(a,b,c,d){var s
if(B.f===c){s=J.a5(a)
b=J.a5(b)
return A.kC(A.aU(A.aU($.ko(),s),b))}if(B.f===d){s=J.a5(a)
b=J.a5(b)
c=J.a5(c)
return A.kC(A.aU(A.aU(A.aU($.ko(),s),b),c))}s=J.a5(a)
b=J.a5(b)
c=J.a5(c)
d=J.a5(d)
d=A.kC(A.aU(A.aU(A.aU(A.aU($.ko(),s),b),c),d))
return d},
eE:function eE(a,b){this.a=a
this.$ti=b},
dV:function dV(a,b,c){this.a=a
this.b=b
this.c=c},
dX:function dX(a){this.a=a},
j1:function j1(){},
F:function F(){},
dG:function dG(a){this.a=a},
aE:function aE(){},
ah:function ah(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
bP:function bP(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
cB:function cB(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
cZ:function cZ(a){this.a=a},
ew:function ew(a){this.a=a},
ar:function ar(a){this.a=a},
dP:function dP(a){this.a=a},
el:function el(){},
cW:function cW(){},
j4:function j4(a){this.a=a},
h8:function h8(a,b,c){this.a=a
this.b=b
this.c=c},
u:function u(){},
ai:function ai(a,b,c){this.a=a
this.b=b
this.$ti=c},
y:function y(){},
k:function k(){},
eQ:function eQ(){},
cX:function cX(a){this.a=a},
dZ:function dZ(a){this.a=a},
nv(a){return a},
nn(a){return a},
np(a){return a},
kB(a){return a},
nk(a,b){var s,r,q,p,o
if(b.length===0)return!1
s=b.split(".")
r=v.G
for(q=s.length,p=0;p<q;++p,r=o){o=r[s[p]]
A.lV(o)
if(o==null)return!1}return a instanceof t.g.a(r)},
oF(a,b){var s,r,q
if(t.gd.b(a))return a
s=t.g.a(v.G.Error)
r=A.r(a)
r=A.ps(s,["Wrapped Dart error thrown from converted Future. See 'error'and 'stack' properties.\n"+r])
if(t.aX.b(a))A.w("Attempting to box non-Dart object.")
q={}
q[$.mD()]=a
r.error=q
r.stack=b.i(0)
return r},
nf(a){return new v.G.Promise(A.a4(new A.hd(a)))},
hy:function hy(a){this.a=a},
hd:function hd(a){this.a=a},
hb:function hb(a){this.a=a},
hc:function hc(a){this.a=a},
eU(a){var s
if(typeof a=="function")throw A.c(A.U("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(){return b(c)}}(A.ow,a)
s[$.bG()]=a
return s},
aw(a){var s
if(typeof a=="function")throw A.c(A.U("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d){return b(c,d,arguments.length)}}(A.ox,a)
s[$.bG()]=a
return s},
a4(a){var s
if(typeof a=="function")throw A.c(A.U("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e){return b(c,d,e,arguments.length)}}(A.oy,a)
s[$.bG()]=a
return s},
k_(a){var s
if(typeof a=="function")throw A.c(A.U("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e,f){return b(c,d,e,f,arguments.length)}}(A.oz,a)
s[$.bG()]=a
return s},
by(a){var s
if(typeof a=="function")throw A.c(A.U("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e,f,g){return b(c,d,e,f,g,arguments.length)}}(A.oA,a)
s[$.bG()]=a
return s},
kJ(a){var s
if(typeof a=="function")throw A.c(A.U("Attempting to rewrap a JS function.",null))
s=function(b,c){return function(d,e,f,g,h){return b(c,d,e,f,g,h,arguments.length)}}(A.oB,a)
s[$.bG()]=a
return s},
ow(a){return a.$0()},
ox(a,b,c){if(c>=1)return a.$1(b)
return a.$0()},
oy(a,b,c,d){if(d>=2)return a.$2(b,c)
if(d===1)return a.$1(b)
return a.$0()},
oz(a,b,c,d,e){if(e>=3)return a.$3(b,c,d)
if(e===2)return a.$2(b,c)
if(e===1)return a.$1(b)
return a.$0()},
oA(a,b,c,d,e,f){if(f>=4)return a.$4(b,c,d,e)
if(f===3)return a.$3(b,c,d)
if(f===2)return a.$2(b,c)
if(f===1)return a.$1(b)
return a.$0()},
oB(a,b,c,d,e,f,g){if(g>=5)return a.$5(b,c,d,e,f)
if(g===4)return a.$4(b,c,d,e)
if(g===3)return a.$3(b,c,d)
if(g===2)return a.$2(b,c)
if(g===1)return a.$1(b)
return a.$0()},
k9(a,b){return a[b]},
m7(a,b,c){return a[b].apply(a,c)},
ps(a,b){var s,r
if(b==null)return new a()
if(b instanceof Array)switch(b.length){case 0:return new a()
case 1:return new a(b[0])
case 2:return new a(b[0],b[1])
case 3:return new a(b[0],b[1],b[2])
case 4:return new a(b[0],b[1],b[2],b[3])}s=[null]
B.b.a3(s,b)
r=a.bind.apply(a,s)
String(r)
return new r()},
Y(a,b){var s=new A.j($.m,b.h("j<0>")),r=new A.at(s,b.h("at<0>"))
a.then(A.bB(new A.kh(r),1),A.bB(new A.ki(r),1))
return s},
kh:function kh(a){this.a=a},
ki:function ki(a){this.a=a},
ju:function ju(){},
jv:function jv(a){this.a=a},
nI(a){var s
switch(a){case 18:s=B.ab
break
case 23:s=B.ac
break
case 9:s=B.ad
break
default:s=null
break}return s},
cV:function cV(a,b){this.a=a
this.b=b},
al:function al(a,b,c){this.a=a
this.b=b
this.c=c},
aS:function aS(){},
ev:function ev(a,b){this.a=a
this.b=b},
bU:function bU(a,b){this.a=a
this.b=b},
eu:function eu(a){this.a=a},
lA(a,b,c,d,e,f,g){return new A.bT(d,b,c,e,f,a,g)},
bT:function bT(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
hP:function hP(){},
fN:function fN(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.r=_.f=_.e=_.d=null
_.w=!1},
fX:function fX(a){this.a=a},
fW:function fW(a){this.a=a},
fY:function fY(a){this.a=a},
fU:function fU(a){this.a=a},
fT:function fT(a){this.a=a},
fV:function fV(a){this.a=a},
fP:function fP(a){this.a=a},
fO:function fO(a){this.a=a},
fQ:function fQ(a){this.a=a},
fR:function fR(a,b){this.a=a
this.b=b},
fS:function fS(a,b){this.a=a
this.b=b},
aZ:function aZ(a,b,c,d,e){var _=this
_.a=a
_.b=!1
_.c=b
_.d=null
_.e=c
_.f=d
_.w=_.r=null
_.$ti=e},
jJ:function jJ(a,b){this.a=a
this.b=b},
jK:function jK(a,b,c){this.a=a
this.b=b
this.c=c},
jL:function jL(a,b,c){this.a=a
this.b=b
this.c=c},
hO:function hO(){},
bV:function bV(a,b,c){var _=this
_.a=a
_.b=b
_.d=c
_.e=null
_.f=!0
_.r=!1},
kt(a,b){var s=$.eY()
return new A.e2(A.aB(t.N,t.fN),s,a)},
e2:function e2(a,b,c){this.d=a
this.b=b
this.a=c},
eG:function eG(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
pM(a){var s=J.mP(new v.G.URL(a,"file:///").pathname,"/")
return new A.d1(s,new A.kg(),A.av(s).h("d1<1>"))},
kg:function kg(){},
dL:function dL(a){this.a=a},
hA:function hA(a,b){this.a=a
this.b=b},
nE(a){var s=a.f=!1,r=a.a
r=r.c.d.sqlite3_step(r.b)
A:{if(100===r){s=!0
break A}if(101===r||0===r)break A
s=a.a1(r,"step")}return s},
b8:function b8(){},
hl:function hl(){},
cv:function cv(a){this.a=a},
aG(a){return new A.aV(a)},
l_(a,b){var s,r,q,p
if(b==null)b=$.eY()
for(s=a.length,r=a.$flags|0,q=0;q<s;++q){p=b.bC(256)
r&2&&A.E(a)
a[q]=p}},
aV:function aV(a){this.a=a},
cU:function cU(a){this.a=a},
R:function R(){},
dK:function dK(){},
dJ:function dJ(){},
pP(a,b){var s=null,r=new A.bd(t.bN)
return A.pQ(a,new A.iv(s,s,s,s,s,s,s,s,new A.kk(new A.kj(r,A.eU(new A.kl(r)))),s,s,s,s),b)},
bo:function bo(a){var _=this
_.d=a
_.c=_.b=_.a=null},
kl:function kl(a){this.a=a},
kj:function kj(a,b){this.a=a
this.b=b},
kk:function kk(a){this.a=a},
ik:function ik(a,b){this.a=a
this.b=b},
ie:function ie(a,b,c){this.a=a
this.b=b
this.c=c},
im:function im(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
il:function il(a,b,c){this.b=a
this.c=b
this.d=c},
bl:function bl(){},
bm:function bm(){},
bZ:function bZ(a,b,c){this.a=a
this.b=b
this.c=c},
aI(a,b){var s,r,q,p,o=null
try{o=a.$0()}catch(q){s=A.Z(q)
r=A.X(q)
p=$.m
p.Z(p,s,r)
o=b}return o},
a2(a){var s,r,q,p=0
try{a.$0()}catch(r){q=A.Z(r)
if(q instanceof A.aV){s=q
p=s.a}else{A.X(r)
p=1}}return p},
dS:function dS(a){this.b=this.a=$
this.d=a},
fx:function fx(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
ft:function ft(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fC:function fC(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fE:function fE(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
fH:function fH(a,b){this.a=a
this.b=b},
fw:function fw(a,b,c){this.a=a
this.b=b
this.c=c},
fv:function fv(a){this.a=a},
fF:function fF(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fL:function fL(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fJ:function fJ(a,b){this.a=a
this.b=b},
fI:function fI(a,b){this.a=a
this.b=b},
fB:function fB(a,b,c){this.a=a
this.b=b
this.c=c},
fA:function fA(a,b,c){this.a=a
this.b=b
this.c=c},
fD:function fD(a,b){this.a=a
this.b=b},
fK:function fK(a,b){this.a=a
this.b=b},
fu:function fu(a,b,c){this.a=a
this.b=b
this.c=c},
fy:function fy(a){this.a=a},
fz:function fz(a,b,c){this.a=a
this.b=b
this.c=c},
fG:function fG(a){this.a=a},
fr:function fr(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fq:function fq(a,b,c){this.a=a
this.b=b
this.c=c},
fs:function fs(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
fp:function fp(a,b){this.a=a
this.b=b},
fo:function fo(a,b){this.a=a
this.b=b},
fn:function fn(a,b,c){this.a=a
this.b=b
this.c=c},
ho(a){return v.G.BigInt(a)},
bJ(a){return A.an(v.G.Number(a))},
nq(a){return new A.dL(a)},
cr:function cr(a,b){this.a=a
this.$ti=b},
f_:function f_(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
f1:function f1(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
f0:function f0(a,b,c){this.a=a
this.b=b
this.c=c},
aq(a,b){var s=new A.j($.m,b.h("j<0>")),r=new A.D(s,b.h("D<0>")),q=t.m
A.a1(a,"success",new A.fe(r,a,b),!1,q)
A.a1(a,"error",new A.ff(r,a),!1,q)
return s},
n1(a,b){var s=new A.j($.m,b.h("j<0>")),r=new A.D(s,b.h("D<0>")),q=t.m
A.a1(a,"success",new A.fj(r,a,b),!1,q)
A.a1(a,"error",new A.fk(r,a),!1,q)
A.a1(a,"blocked",new A.fl(r),!1,q)
return s},
bp:function bp(a,b){var _=this
_.c=_.b=_.a=null
_.d=a
_.$ti=b},
iY:function iY(a,b){this.a=a
this.b=b},
iZ:function iZ(a,b){this.a=a
this.b=b},
fe:function fe(a,b,c){this.a=a
this.b=b
this.c=c},
ff:function ff(a,b){this.a=a
this.b=b},
fj:function fj(a,b,c){this.a=a
this.b=b
this.c=c},
fk:function fk(a,b){this.a=a
this.b=b},
fl:function fl(a){this.a=a},
km(){var s=v.G.navigator
if("storage" in s)return s.storage
return null},
lc(a,b,c){var s=a.read(b,c)
return s},
ld(a,b,c){var s=a.write(b,c)
return s},
n9(a){var s=t.cO
if(!(v.G.Symbol.asyncIterator in a))A.w(A.U("Target object does not implement the async iterable interface",null))
return new A.br(new A.h7(),new A.cr(a,s),s.h("br<N.T,l>"))},
h7:function h7(){},
ig:function ig(a){this.a=a},
ih:function ih(a){this.a=a},
ij(a,b){var s=0,r=A.h(t.n),q,p,o
var $async$ij=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:p=v.G
o=A
s=3
return A.b(A.Y(p.fetch(new p.URL(a,A.W(p.location).href),null),t.m),$async$ij)
case 3:q=o.ii(d,null)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$ij,r)},
ii(a,b){var s=0,r=A.h(t.n),q,p,o,n,m
var $async$ii=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:p=new A.dS(A.aB(t.S,t.b9))
o=A
n=A
m=A
s=3
return A.b(new A.ig(p).by(a),$async$ii)
case 3:q=new o.bY(new n.ik(m.nQ(d,p),new A.dZ(new WeakMap())))
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$ii,r)},
bY:function bY(a){this.a=a},
o1(a){var s=new A.dc(a,new A.D(new A.j($.m,t.D),t.F),a.objectStore("files"),a.objectStore("blocks"))
s.e6(a)
return s},
e4(a,b,c){var s=0,r=A.h(t.bd),q,p,o,n,m,l
var $async$e4=A.i(function(d,e){if(d===1)return A.d(e,r)
for(;;)switch(s){case 0:p=t.N
o=new A.f6(a)
n=A.kt("dart-memory",null)
m=$.eY()
l=new A.aO(o,n,new A.bd(t.au),A.cG(p),A.aB(p,t.S),m,b)
l.r=!1
s=3
return A.b(o.bD(),$async$e4)
case 3:s=4
return A.b(l.aT(),$async$e4)
case 4:q=l
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$e4,r)},
f6:function f6(a){this.a=null
this.b=a},
f9:function f9(a){this.a=a},
f8:function f8(a,b,c){this.a=a
this.b=b
this.c=c},
f7:function f7(a){this.a=a},
dc:function dc(a,b,c,d){var _=this
_.a=a
_.b=b
_.d=_.c=!1
_.e=c
_.f=d},
jo:function jo(a){this.a=a},
jp:function jp(a){this.a=a},
jq:function jq(a){this.a=a},
jn:function jn(a){this.a=a},
jr:function jr(a,b,c){this.a=a
this.b=b
this.c=c},
jt:function jt(a,b){this.a=a
this.b=b},
js:function js(a,b){this.a=a
this.b=b},
j5:function j5(a,b,c){this.a=a
this.b=b
this.c=c},
j6:function j6(a,b){this.a=a
this.b=b},
eL:function eL(a,b){this.a=a
this.b=b},
aO:function aO(a,b,c,d,e,f,g){var _=this
_.d=a
_.e=!1
_.f=null
_.r=!0
_.w=b
_.x=c
_.y=d
_.z=e
_.b=f
_.a=g},
hj:function hj(a,b,c){this.a=a
this.b=b
this.c=c},
hk:function hk(){},
hi:function hi(a,b){this.a=a
this.b=b},
eH:function eH(a,b,c){this.a=a
this.b=b
this.c=c},
jm:function jm(a,b){this.a=a
this.b=b},
S:function S(){},
da:function da(a,b){var _=this
_.w=a
_.d=b
_.c=_.b=_.a=null},
d6:function d6(a,b,c){var _=this
_.w=a
_.x=b
_.d=c
_.c=_.b=_.a=null},
c8:function c8(a,b,c){var _=this
_.w=a
_.x=b
_.d=c
_.c=_.b=_.a=null},
cg:function cg(a,b,c,d,e){var _=this
_.w=a
_.x=b
_.y=c
_.z=d
_.d=e
_.c=_.b=_.a=null},
ly(a){var s=A.kt("dart-memory",null),r=$.eY()
return new A.bS(s,r,a)},
er(a,b){var s=0,r=A.h(t.cf),q,p,o,n,m,l,k,j
var $async$er=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:j=A.km()
if(j==null)throw A.c(A.aG(1))
p=t.m
s=3
return A.b(A.Y(j.getDirectory(),p),$async$er)
case 3:o=d
n=A.pM(a),m=J.ap(n.a),n=new A.d2(m,n.b),l=null
case 4:if(!n.k()){s=6
break}s=7
return A.b(A.Y(o.getDirectoryHandle(m.gl(),{create:!0}),p),$async$er)
case 7:k=d
case 5:l=o,o=k
s=4
break
case 6:q=new A.T(l,o)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$er,r)},
es(a){var s=0,r=A.h(t.m),q
var $async$es=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:s=3
return A.b(A.er(a,!0),$async$es)
case 3:q=c.b
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$es,r)},
hM(a,b){var s=0,r=A.h(t.v),q,p
var $async$hM=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:if(A.km()==null)throw A.c(A.aG(1))
p=A
s=3
return A.b(A.es(a),$async$hM)
case 3:q=p.hL(d,!1,b)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$hM,r)},
hL(a,b,c){var s=0,r=A.h(t.v),q,p
var $async$hL=A.i(function(d,e){if(d===1)return A.d(e,r)
for(;;)switch(s){case 0:p=A.ly(c)
s=3
return A.b(p.a6(a,!1),$async$hL)
case 3:q=p
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$hL,r)},
bI:function bI(a,b,c){this.c=a
this.a=b
this.b=c},
bS:function bS(a,b,c){var _=this
_.d=null
_.e=a
_.b=b
_.a=c},
hN:function hN(a,b){this.a=a
this.b=b},
eP:function eP(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
jz:function jz(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
nQ(a,b){var s=A.W(a.exports.memory)
b.b!==$&&A.mj()
b.b=s
s=new A.i9(s,b,a.exports)
s.e4(a,b)
return s},
kE(a,b){var s,r=A.ad(a.buffer,b,null)
for(s=0;r[s]!==0;)++s
return s},
c_(a,b,c){var s=a.buffer
return B.y.dq(A.ad(s,b,c==null?A.kE(a,b):c))},
iu(a,b,c){var s
if(b===0)return null
s=a.buffer
return B.y.dq(A.ad(s,b,c==null?A.kE(a,b):c))},
i9:function i9(a,b,c){var _=this
_.b=a
_.c=b
_.d=c
_.w=_.r=null},
ia:function ia(a){this.a=a},
ib:function ib(a){this.a=a},
ic:function ic(a){this.a=a},
id:function id(a){this.a=a},
k5(){var s=0,r=A.h(t.eJ),q,p,o,n,m,l
var $async$k5=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:m=new v.G.MessageChannel()
l=$.dE()
s=l!=null?3:5
break
case 3:p=A.p7()
s=6
return A.b(A.d0(l,p,null,null,!1),$async$k5)
case 6:o=b
s=4
break
case 5:o=null
p=null
case 4:n=m.port2
q=new A.T({port:m.port1,lockName:p},new A.cu(n,p,o))
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$k5,r)},
p7(){var s,r
for(s=0,r="channel-close-";s<16;++s)r+=A.bi(97+$.mE().bC(26))
return r.charCodeAt(0)==0?r:r},
mT(a){return new A.dN(a)},
cu:function cu(a,b,c){this.a=a
this.b=b
this.c=c},
hC:function hC(){},
hG:function hG(a){this.a=a},
hH:function hH(a){this.a=a},
hF:function hF(a){this.a=a},
hE:function hE(a){this.a=a},
hD:function hD(a){this.a=a},
dN:function dN(a){this.a=a},
fM:function fM(){},
dR:function dR(a){this.a=a},
fm:function fm(a,b){this.c=a
this.a=b},
bn:function bn(){},
e0(a,b,c){var s=0,r=A.h(t.gk),q,p,o
var $async$e0=A.i(function(d,e){if(d===1)return A.d(e,r)
for(;;)switch(s){case 0:s=3
return A.b(A.es(a),$async$e0)
case 3:p=e
o=A.ly(c)
s=b?4:5
break
case 4:s=6
return A.b(o.a6(p,!0),$async$e0)
case 6:case 5:q=new A.e_(o,p,b)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$e0,r)},
e_:function e_(a,b,c){this.a=a
this.b=b
this.c=c},
hh:function hh(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=0},
d0(a,b,c,d,e){var s,r,q={},p=new A.j($.m,t.cp),o=new A.D(p,t.eP)
q.a=null
s={steal:e}
if(c!=null)s.signal=c
r=t.X
A.ks(A.Y(a.request(b,s,A.aw(new A.io(q,o))),r),new A.ip(q,d,o),r,t.K)
return p},
io:function io(a,b){this.a=a
this.b=b},
ip:function ip(a,b,c){this.a=a
this.b=b
this.c=c},
az:function az(a){this.a=a},
dT:function dT(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.f=_.e=null},
h_:function h_(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
fZ:function fZ(a,b){this.a=a
this.b=b},
h0:function h0(a){this.a=a},
cK:function cK(a){this.a=!1
this.b=a},
hx:function hx(a,b){this.a=a
this.b=b},
hw:function hw(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
hv:function hv(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
mZ(a){var s,r,q,p,o=A.t([],t.gQ),n=t.c.a(a.a),m=t.r.b(n)?n:new A.ay(n,A.av(n).h("ay<1,C>"))
for(s=J.dD(m),r=0;r<s.gj(m)/2;++r){q=r*2
o.push(new A.T(A.la(B.a8,s.n(m,q)),s.n(m,q+1)))}s=A.bw(a.b)
q=A.bw(a.c)
p=A.bw(a.d)
return new A.b9(o,s,q,A.bw(a.g),p)},
b9:function b9(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
nF(a){var s
if(J.M(a.t,"errorResponse")){s=A.n3(a)
if(s!=null&&s instanceof A.b3)return s
else return new A.cS(a.e)}else return new A.cS("Did not respond with expected type, got "+A.r(a))},
n3(a){var s=a.s
switch(s==null?null:A.an(s)){case 0:s=A.n4(t.c.a(a.r))
break
case 1:s=B.j
break
default:s=null
break}return s},
n4(a){var s,r,q,p,o=null,n=a.length>=8,m=o,l=o,k=o,j=o,i=o,h=o,g=o
if(n){s=a[0]
m=a[1]
l=a[2]
k=a[3]
j=a[4]
i=a[5]
h=a[6]
g=a[7]}else s=o
if(!n)throw A.c(A.x("Pattern matching error"))
n=new A.h5()
l=A.an(A.bx(l))
A.dz(s)
r=n.$1(m)
q=n.$1(j)
if(i!=null&&h!=null){t.c.a(i)
t.a.a(h)
p=new A.aM(i,h,A.ad(h,0,o))}else p=o
n=n.$1(k)
A.lU(g)
return new A.bT(s,r,l,g==null?o:A.an(g),n,q,p)},
n5(a){var s,r,q,p,o,n,m=null,l=a.r
A:{if(l==null){s=m
break A}s=A.lD(l)
break A}r=a.b
if(r==null)r=m
q=a.e
if(q==null)q=m
p=a.f
if(p==null)p=m
o=s==null
n=o?m:s.a
s=o?m:s.b
o=a.d
if(o==null)o=m
return[a.a,r,a.c,q,p,n,s,o]},
nG(a5,a6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=null,a1=v.G,a2=new a1.Array(),a3=new a1.ArrayBuffer(512),a4=new A.hh(a3,512,"transfer" in a3)
a6.dh(a5)
for(s=a5.a,r=s.c,q=s.b,p=r.d,r=r.b,o=0,n=!0;A.nE(a5);){if(n){o=p.sqlite3_column_count(q)
n=!1}m=a4.d
l=a4.d=m+o
if(l>a4.b)a4.eo(l)
l=new a1.DataView(a4.a,m,o)
k=new a1.Array(o)
for(j=0;j<o;++j){switch(p.sqlite3_column_type(q,j)){case 1:i=p.sqlite3_column_int64(q,j)
h=a1.Number(i)
if(a1.Number.isSafeInteger(h)){i=h
g=B.o}else g=B.p
break
case 2:i=p.sqlite3_column_double(q,j)
g=B.q
break
case 3:f=p.sqlite3_column_text(q,j)
e=p.sqlite3_column_bytes(q,j)
d=r.buffer
f=new Uint8Array(d,f,e)
c=new A.cf(!1).bd(f,0,a0,!0)
i=c
g=B.r
break
case 4:f=p.sqlite3_column_bytes(q,j)
b=new Uint8Array(f)
e=p.sqlite3_column_bytes(q,j)
A.bQ(0,e,f)
s.dY(j,b,0,e)
i=b
g=B.t
break
case 5:default:i=a0
g=B.u}k[j]=i
l.setUint8(j,g.a)}a2.push(k)}a=new a1.Array(o)
for(j=0;j<o;++j){a1=p.sqlite3_column_name(q,j)
s=r.buffer
l=A.kE(r,a1)
a1=new Uint8Array(s,a1,l)
a[j]=new A.cf(!1).bd(a1,0,a0,!0)}return A.md(!1,a,0,0,a2,a0,a4.hx(0))},
pH(a){if(a==="sharedCompatibilityCheck"||a==="dedicatedCompatibilityCheck"||a==="dedicatedInSharedCompatibilityCheck")return!0
else return!1},
h5:function h5(){},
md(a,b,c,d,e,f,g){return{c:b,n:f,v:g,r:e,x:a,y:c,i:d,t:"rowsResponse"}},
ck(a){var s,r,q,p,o=v.G,n=new o.Array()
switch(a.t){case"connect":n.push(a.r.port)
break
case"fileSystemAccess":s=a.b
if(s!=null)n.push(s)
break
case"runQuery":n.push(a.v)
break
case"simpleSuccessResponse":r=a.r
if(r!=null){o=o.ArrayBuffer
o=r instanceof o
q=r}else{q=null
o=!1}if(o)n.push(q)
break
case"endpointResponse":n.push(a.r.port)
break
case"rowsResponse":p=a.v
if(p!=null)n.push(p)
break}return n},
px(a,b,c,d,e){switch(a.t){case"abort":return b.$1(a)
case"notifyUpdate":case"notifyCommit":case"notifyRollback":return c.$1(a)
case"simpleSuccessResponse":case"endpointResponse":case"rowsResponse":case"errorResponse":return e.$1(a)
default:return d.$1(a)}},
ed:function ed(a,b){this.a=a
this.b=b},
hJ:function hJ(){},
na(a){var s,r
for(s=0;s<5;++s){r=B.a5[s]
if(r.c===a)return r}throw A.c(A.U("Unknown FS implementation: "+a,null))},
nM(a){var s,r,q,p,o,n,m,l,k,j=null
A:{if(a==null){s=j
r=B.u
break A}q=A.kN(a)
p=q?a:j
if(q){s=p
r=B.o
break A}q=a instanceof A.dL
if(q)o=a
else o=j
if(q){s=o.a
r=B.p
break A}q=typeof a=="number"
n=q?a:j
if(q){s=n
r=B.q
break A}q=typeof a=="string"
m=q?a:j
if(q){s=m
r=B.r
break A}q=t.p.b(a)
l=q?a:j
if(q){s=l
r=B.t
break A}q=A.k0(a)
k=q?a:j
if(q){s=k
r=B.I
break A}throw A.c(A.U("Unsupported value: "+A.r(a),j))}return new A.T(r,s)},
lD(a){var s,r,q,p,o,n
if(a instanceof A.aM)return new A.T(a.a,a.b)
s=[]
r=J.dD(a)
q=r.gj(a)
p=new Uint8Array(q)
for(o=0;o<r.gj(a);++o){n=A.nM(r.n(a,o))
p[o]=n.a.a
s.push(n.b)}return new A.T(s,t.a.a(B.d.ga4(p)))},
aN:function aN(a,b,c){this.c=a
this.a=b
this.b=c},
am:function am(a,b){this.a=a
this.b=b},
aM:function aM(a,b,c){this.a=a
this.b=b
this.c=c},
eW(){var s=0,r=A.h(t.y),q,p=2,o=[],n=[],m,l,k,j,i,h
var $async$eW=A.i(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:i=v.G
if(!("indexedDB" in i)||!("FileReader" in i)){q=!1
s=1
break}m=A.W(i.indexedDB)
i=$.dE()
i=i==null?null:A.d0(i,"drift_mock_db",null,null,!1)
s=3
return A.b(t.U.b(i)?i:A.cb(i,t.J),$async$eW)
case 3:l=b
p=5
s=8
return A.b(A.n0(m.open("drift_mock_db"),t.m),$async$eW)
case 8:k=b
k.close()
m.deleteDatabase("drift_mock_db")
n.push(7)
s=6
break
case 5:p=4
h=o.pop()
q=!1
n=[1]
s=6
break
n.push(7)
s=6
break
case 4:n=[2]
case 6:p=2
i=l
if(i!=null)i.a.L()
s=n.pop()
break
case 7:q=!0
s=1
break
case 1:return A.e(q,r)
case 2:return A.d(o.at(-1),r)}})
return A.f($async$eW,r)},
k3(a){return A.pt(a)},
pt(a){var s=0,r=A.h(t.y),q,p=2,o=[],n,m,l,k,j,i
var $async$k3=A.i(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j={}
j.a=null
p=4
n=A.W(v.G.indexedDB)
m=n.open(a,1)
m.onupgradeneeded=A.aw(new A.k4(j,m))
s=7
return A.b(A.n_(m,t.m),$async$k3)
case 7:l=c
if(j.a==null)j.a=!0
l.close()
p=2
s=6
break
case 4:p=3
i=o.pop()
s=6
break
case 3:s=2
break
case 6:j=j.a
q=j===!0
s=1
break
case 1:return A.e(q,r)
case 2:return A.d(o.at(-1),r)}})
return A.f($async$k3,r)},
cm(){var s=0,r=A.h(t.r),q,p=2,o=[],n=[],m,l,k,j,i,h,g
var $async$cm=A.i(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:h=A.km()
if(h==null){q=B.E
s=1
break}j=t.m
s=3
return A.b(A.Y(h.getDirectory(),j),$async$cm)
case 3:m=b
p=5
s=8
return A.b(A.Y(m.getDirectoryHandle("drift_db",{create:!1}),j),$async$cm)
case 8:m=b
p=2
s=7
break
case 5:p=4
g=o.pop()
q=B.E
s=1
break
s=7
break
case 4:s=2
break
case 7:l=A.t([],t.s)
j=new A.bu(A.eX(A.n9(m),"stream",t.K))
p=9
case 12:s=14
return A.b(j.k(),$async$cm)
case 14:if(!b){s=13
break}k=j.gl()
if(J.M(k.kind,"directory"))J.kZ(l,k.name)
s=12
break
case 13:n.push(11)
s=10
break
case 9:n=[2]
case 10:p=2
s=15
return A.b(j.p(),$async$cm)
case 15:s=n.pop()
break
case 11:q=l
s=1
break
case 1:return A.e(q,r)
case 2:return A.d(o.at(-1),r)}})
return A.f($async$cm,r)},
n_(a,b){var s=new A.j($.m,b.h("j<0>")),r=new A.D(s,b.h("D<0>")),q=t.m
A.a1(a,"success",new A.fc(r,a,b),!1,q)
A.a1(a,"error",new A.fd(r,a),!1,q)
return s},
n0(a,b){var s=new A.j($.m,b.h("j<0>")),r=new A.D(s,b.h("D<0>")),q=t.m
A.a1(a,"success",new A.fg(r,a,b),!1,q)
A.a1(a,"error",new A.fh(r,a),!1,q)
A.a1(a,"blocked",new A.fi(r,a),!1,q)
return s},
k4:function k4(a,b){this.a=a
this.b=b},
fc:function fc(a,b,c){this.a=a
this.b=b
this.c=c},
fd:function fd(a,b){this.a=a
this.b=b},
fg:function fg(a,b,c){this.a=a
this.b=b
this.c=c},
fh:function fh(a,b){this.a=a
this.b=b},
fi:function fi(a,b){this.a=a
this.b=b},
hB:function hB(a,b){this.a=a
this.b=b},
cz:function cz(a,b){this.a=a
this.b=b},
aT:function aT(a,b){this.a=a
this.b=b},
cS:function cS(a){this.a=a},
b3:function b3(a){this.a=a},
oH(a){var s=a.gdz()
return new A.br(new A.jZ(),s,A.B(s).h("br<N.T,l>"))},
lG(a,b){var s=A.t([],t.W),r=b==null?a.b:b
return new A.c4(a,r,new A.dr(),new A.dr(),new A.dr(),s)},
nY(a,b,c){var s=t.S
s=new A.c2(c,A.t([],t.bZ),a.a,new A.at(new A.j($.m,t.D),t.h),A.aB(s,t.dn),A.aB(s,t.m))
s.e3(a)
s.e5(a,b,c)
return s},
lX(a){var s
switch(a.a){case 0:s="/database"
break
case 1:s="/database-journal"
break
default:s=null}return s},
b0(){var s=0,r=A.h(t.eN),q,p=2,o=[],n=[],m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$b0=A.i(function(a0,a1){if(a0===1){o.push(a1)
s=p}for(;;)switch(s){case 0:b=A.km()
if(b==null){q=B.m
s=1
break}m=null
l=null
k=null
j=null
i=!1
p=4
d=$.dE()
d=d==null?null:A.d0(d,"_drift_feature_detection",null,null,!1)
s=7
return A.b(t.U.b(d)?d:A.cb(d,t.J),$async$b0)
case 7:j=a1
d=t.m
s=8
return A.b(A.Y(b.getDirectory(),d),$async$b0)
case 8:m=a1
s=9
return A.b(A.Y(m.getFileHandle("_drift_feature_detection",{create:!0}),d),$async$b0)
case 9:l=a1
s=10
return A.b(A.dC(l),$async$b0)
case 10:h=a1
g=null
f=null
g=h.a
f=h.b
i=g
k=f
e=A.ku(k,"getSize",null,null,null,null)
s=typeof e==="object"?11:12
break
case 11:s=13
return A.b(A.Y(A.W(e),t.X),$async$b0)
case 13:q=B.m
n=[1]
s=5
break
case 12:g=i
q=new A.dl(!0,g)
n=[1]
s=5
break
n.push(6)
s=5
break
case 4:p=3
a=o.pop()
q=B.m
n=[1]
s=5
break
n.push(6)
s=5
break
case 3:n=[2]
case 5:p=2
g=j
if(g!=null)g.a.L()
if(k!=null)k.close()
s=m!=null&&l!=null?14:15
break
case 14:s=16
return A.b(A.Y(m.removeEntry("_drift_feature_detection",{recursive:!1}),t.X),$async$b0)
case 16:case 15:s=n.pop()
break
case 6:case 1:return A.e(q,r)
case 2:return A.d(o.at(-1),r)}})
return A.f($async$b0,r)},
dC(a){return A.pj(a)},
pj(a){var s=0,r=A.h(t.f9),q,p=2,o=[],n,m,l,k,j,i
var $async$dC=A.i(function(b,c){if(b===1){o.push(c)
s=p}for(;;)switch(s){case 0:j=null
p=4
l=t.m
s=7
return A.b(A.Y(a.createSyncAccessHandle({mode:"readwrite-unsafe"}),l),$async$dC)
case 7:j=c
s=8
return A.b(A.Y(a.createSyncAccessHandle({mode:"readwrite-unsafe"}),l),$async$dC)
case 8:n=c
n.close()
l=j
q=new A.T(!0,l)
s=1
break
p=2
s=6
break
case 4:p=3
i=o.pop()
l=j
if(l!=null)l.close()
s=9
return A.b(A.Y(a.createSyncAccessHandle(),t.m),$async$dC)
case 9:m=c
q=new A.T(!1,m)
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.e(q,r)
case 2:return A.d(o.at(-1),r)}})
return A.f($async$dC,r)},
jZ:function jZ(){},
dr:function dr(){this.a=null},
c4:function c4(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=null
_.r=1
_.w=f},
iT:function iT(a){this.a=a},
iX:function iX(a,b){this.a=a
this.b=b},
iU:function iU(a,b){this.a=a
this.b=b},
iV:function iV(a){this.a=a},
iW:function iW(a,b){this.a=a
this.b=b},
c2:function c2(a,b,c,d,e,f){var _=this
_.w=a
_.x=b
_.a=c
_.b=d
_.d=_.c=null
_.e=0
_.f=e
_.r=f},
iH:function iH(a){this.a=a},
iK:function iK(a,b,c){this.a=a
this.b=b
this.c=c},
iN:function iN(a,b){this.a=a
this.b=b},
iQ:function iQ(a,b,c){this.a=a
this.b=b
this.c=c},
iJ:function iJ(a,b){this.a=a
this.b=b},
iI:function iI(a,b){this.a=a
this.b=b},
iP:function iP(a,b){this.a=a
this.b=b},
iO:function iO(a,b){this.a=a
this.b=b},
iS:function iS(a,b){this.a=a
this.b=b},
iR:function iR(a,b){this.a=a
this.b=b},
iL:function iL(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
iM:function iM(a,b){this.a=a
this.b=b},
iG:function iG(a){this.a=a},
dU:function dU(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=1
_.Q=_.z=_.y=_.x=null},
h3:function h3(a){this.a=a},
h2:function h2(a){this.a=a},
h1:function h1(a,b){this.a=a
this.b=b},
iq:function iq(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=0
_.e=d
_.f=0
_.w=_.r=null
_.x=e
_.y=f
_.Q=$},
ir:function ir(a,b){this.a=a
this.b=b},
is:function is(a,b){this.a=a
this.b=b},
it:function it(a){this.a=a},
nR(){var s=v.G
if(A.nk(s,"DedicatedWorkerGlobalScope"))return new A.eA(s,new A.eB(s.location.href))
else return new A.eO(s,new A.eB(s.location.href))},
dx:function dx(){},
eA:function eA(a,b){this.a=a
this.b=b},
eO:function eO(a,b){this.a=a
this.b=b},
jF:function jF(a){this.a=a},
jG:function jG(a,b,c){this.a=a
this.b=b
this.c=c},
jE:function jE(a){this.a=a},
jC:function jC(a){this.a=a},
jD:function jD(a){this.a=a},
eB:function eB(a){this.a=a},
j_:function j_(a){this.a=a},
nL(a){var s={},r=A.t([],t.ey),q=A.cG(t.N)
s.a=A.t([],t.x)
return new A.aH(new A.i2(new A.hY(s,r,a,new A.i3(q),new A.i0(r,q),new A.i1(q)),new A.i4(s,r)),t.aT)},
i3:function i3(a){this.a=a},
i0:function i0(a,b){this.a=a
this.b=b},
i1:function i1(a){this.a=a},
hY:function hY(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
hZ:function hZ(a){this.a=a},
i_:function i_(a){this.a=a},
i4:function i4(a,b){this.a=a
this.b=b},
i2:function i2(a,b){this.a=a
this.b=b},
hX:function hX(a,b){this.a=a
this.b=b},
bv:function bv(a,b){this.a=a
this.b=b},
aL:function aL(a,b){this.a=a
this.b=b},
nZ(){return new A.c5()},
f2:function f2(){},
dI:function dI(a,b,c){this.a=a
this.b=b
this.c=c},
f3:function f3(a){this.a=a},
f4:function f4(a,b){this.a=a
this.b=b},
f5:function f5(a,b,c){this.a=a
this.b=b
this.c=c},
c5:function c5(){this.a=!1
this.b=null},
bW:function bW(){},
eI:function eI(){},
as:function as(a,b){this.a=a
this.b=b},
a1(a,b,c,d,e){var s
if(c==null)s=null
else{s=A.m3(new A.j2(c),t.m)
s=s==null?null:A.aw(s)}s=new A.d8(a,b,s,!1,e.h("d8<0>"))
s.c7()
return s},
m3(a,b){var s=$.m
if(s===B.c)return a
return s.di(a,b)},
kr:function kr(a,b){this.a=a
this.$ti=b},
c9:function c9(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
d8:function d8(a,b,c,d,e){var _=this
_.a=0
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
j2:function j2(a){this.a=a},
j3:function j3(a){this.a=a},
mk(a){return v.mangledGlobalNames[a]},
pN(a){if(typeof dartPrint=="function"){dartPrint(a)
return}if(typeof console=="object"&&typeof console.log!="undefined"){console.log(a)
return}if(typeof print=="function"){print(a)
return}throw"Unable to print message: "+String(a)},
no(a,b){return b in a},
ku(a,b,c,d,e,f){var s
if(c==null)return a[b]()
else if(d==null)return a[b](c)
else if(e==null)return a[b](c,d)
else{s=a[b](c,d,e)
return s}},
m9(a,b,c,d,e,f){var s,r=b.a,q=b.b,p=r.d,o=p.sqlite3_extended_errcode(q),n=p.sqlite3_error_offset(q)
A:{if(n<0){n=null
break A}break A}s=a.a
return new A.bT(A.c_(r.b,p.sqlite3_errmsg(q),null),A.c_(s.b,s.d.sqlite3_errstr(o),null)+" (code "+A.r(o)+")",c,n,d,e,f)},
kW(a,b,c,d,e){throw A.c(A.m9(a.a,a.b,b,c,d,e))},
lf(a,b){var s,r
for(s=b,r=0;r<16;++r)s+=A.bi("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ012346789".charCodeAt(a.bC(61)))
return s.charCodeAt(0)==0?s:s},
hI(a){var s=0,r=A.h(t.dI),q
var $async$hI=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:s=3
return A.b(A.Y(a.arrayBuffer(),t.a),$async$hI)
case 3:q=c
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$hI,r)},
ln(a,b,c,d){A.ku(a,"setBigInt64",b,c,!0,null)},
pK(){var s=A.nR(),r=t.L
new A.iq(s,new A.f2(),A.t([],t.bj),A.aB(t.S,t.eX),new A.cK(A.kx(r)),new A.cK(A.kx(r))).aG()}},B={}
var w=[A,J,B]
var $={}
A.kv.prototype={}
J.z.prototype={
X(a,b){return a===b},
gv(a){return A.cR(a)},
i(a){return"Instance of '"+A.en(a)+"'"},
gA(a){return A.bC(A.kK(this))}}
J.e7.prototype={
i(a){return String(a)},
gv(a){return a?519018:218159},
gA(a){return A.bC(t.y)},
$iA:1,
$iP:1}
J.cD.prototype={
X(a,b){return null==b},
i(a){return"null"},
gv(a){return 0},
$iA:1,
$iy:1}
J.G.prototype={$il:1}
J.aQ.prototype={
gv(a){return 0},
i(a){return String(a)}}
J.em.prototype={}
J.bk.prototype={}
J.a6.prototype={
i(a){var s=a[$.mm()]
if(s==null)s=a[$.bG()]
if(s==null)return this.e0(a)
return"JavaScript function for "+J.aK(s)}}
J.a_.prototype={
gv(a){return 0},
i(a){return String(a)}}
J.ba.prototype={
gv(a){return 0},
i(a){return String(a)}}
J.o.prototype={
F(a,b){a.$flags&1&&A.E(a,29)
a.push(b)},
t(a,b){var s
a.$flags&1&&A.E(a,"remove",1)
for(s=0;s<a.length;++s)if(J.M(a[s],b)){a.splice(s,1)
return!0}return!1},
a3(a,b){var s
a.$flags&1&&A.E(a,"addAll",2)
if(Array.isArray(b)){this.eb(a,b)
return}for(s=J.ap(b);s.k();)a.push(s.gl())},
eb(a,b){var s,r=b.length
if(r===0)return
if(a===b)throw A.c(A.a3(a))
for(s=0;s<r;++s)a.push(b[s])},
V(a){a.$flags&1&&A.E(a,"clear","clear")
a.length=0},
dB(a,b,c){return new A.aC(a,b,A.av(a).h("@<1>").M(c).h("aC<1,2>"))},
S(a,b){return A.hV(a,b,null,A.av(a).c)},
dv(a,b){var s,r,q=a.length
for(s=0;s<q;++s){r=a[s]
if(b.$1(r))return r
if(a.length!==q)throw A.c(A.a3(a))}throw A.c(A.e5())},
C(a,b){return a[b]},
ga5(a){if(a.length>0)return a[0]
throw A.c(A.e5())},
E(a,b,c,d,e){var s,r,q,p,o
a.$flags&2&&A.E(a,5)
A.bQ(b,c,a.length)
s=c-b
if(s===0)return
A.ae(e,"skipCount")
if(t.j.b(d)){r=d
q=e}else{r=J.kq(d,e).ct(0,!1)
q=0}p=J.dD(r)
if(q+s>p.gj(r))throw A.c(A.lh())
if(q<b)for(o=s-1;o>=0;--o)a[b+o]=p.n(r,q+o)
else for(o=0;o<s;++o)a[b+o]=p.n(r,q+o)},
dV(a,b){var s,r,q,p,o
a.$flags&2&&A.E(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.oP()
if(s===2){r=a[0]
q=a[1]
if(b.$2(r,q)>0){a[0]=q
a[1]=r}return}p=0
if(A.av(a).c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.bB(b,2))
if(p>0)this.eR(a,p)},
dU(a){return this.dV(a,null)},
eR(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
i(a){return A.hm(a,"[","]")},
gu(a){return new J.dF(a,a.length,A.av(a).h("dF<1>"))},
gv(a){return A.cR(a)},
gj(a){return a.length},
n(a,b){if(!(b>=0&&b<a.length))throw A.c(A.kS(a,b))
return a[b]},
q(a,b,c){a.$flags&2&&A.E(a)
if(!(b>=0&&b<a.length))throw A.c(A.kS(a,b))
a[b]=c},
$in:1,
$ip:1}
J.e6.prototype={
hz(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.en(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.hn.prototype={}
J.dF.prototype={
gl(){var s=this.d
return s==null?this.$ti.c.a(s):s},
k(){var s,r=this,q=r.a,p=q.length
if(r.b!==p)throw A.c(A.Q(q))
s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0}}
J.cE.prototype={
ac(a,b){var s
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gcl(b)
if(this.gcl(a)===s)return 0
if(this.gcl(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gcl(a){return a===0?1/a<0:a<0},
i(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gv(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
bN(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
P(a,b){return(a|0)===a?a/b|0:this.f_(a,b)},
f_(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.c(A.bX("Result of truncating division is "+A.r(s)+": "+A.r(a)+" ~/ "+b))},
D(a,b){var s
if(a>0)s=this.eX(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
eX(a,b){return b>31?0:a>>>b},
gA(a){return A.bC(t.o)},
$iH:1}
J.cC.prototype={
gA(a){return A.bC(t.S)},
$iA:1,
$ia:1}
J.e8.prototype={
gA(a){return A.bC(t.i)},
$iA:1}
J.aP.prototype={
dX(a,b){var s=A.t(a.split(b),t.s)
return s},
cI(a,b,c){return a.substring(b,A.bQ(b,c,a.length))},
cF(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.c(B.Q)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
hq(a,b,c){var s=b-a.length
if(s<=0)return a
return this.cF(c,s)+a},
ac(a,b){var s
if(a===b)s=0
else s=a<b?-1:1
return s},
i(a){return a},
gv(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gA(a){return A.bC(t.N)},
gj(a){return a.length},
$iA:1,
$iC:1}
A.aX.prototype={
gu(a){return new A.dM(J.ap(this.gaD()),A.B(this).h("dM<1,2>"))},
gj(a){return J.cp(this.gaD())},
S(a,b){var s=A.B(this)
return A.l4(J.kq(this.gaD(),b),s.c,s.y[1])},
C(a,b){return A.B(this).y[1].a(J.kp(this.gaD(),b))},
i(a){return J.aK(this.gaD())}}
A.dM.prototype={
k(){return this.a.k()},
gl(){return this.$ti.y[1].a(this.a.gl())}}
A.b6.prototype={
gaD(){return this.a}}
A.d7.prototype={$in:1}
A.d4.prototype={
n(a,b){return this.$ti.y[1].a(J.mJ(this.a,b))},
q(a,b,c){J.kY(this.a,b,this.$ti.c.a(c))},
E(a,b,c,d,e){var s=this.$ti
J.mO(this.a,b,c,A.l4(d,s.y[1],s.c),e)},
R(a,b,c,d){return this.E(0,b,c,d,0)},
$in:1,
$ip:1}
A.ay.prototype={
gaD(){return this.a}}
A.bc.prototype={
i(a){return"LateInitializationError: "+this.a}}
A.kf.prototype={
$0(){return A.he(null,t.H)},
$S:5}
A.hK.prototype={}
A.n.prototype={}
A.ac.prototype={
gu(a){var s=this
return new A.bL(s,s.gj(s),A.B(s).h("bL<ac.E>"))},
hc(a,b){var s,r,q,p=this,o=p.gj(p)
if(b.length!==0){if(o===0)return""
s=A.r(p.C(0,0))
if(o!==p.gj(p))throw A.c(A.a3(p))
for(r=s,q=1;q<o;++q){r=r+b+A.r(p.C(0,q))
if(o!==p.gj(p))throw A.c(A.a3(p))}return r.charCodeAt(0)==0?r:r}else{for(q=0,r="";q<o;++q){r+=A.r(p.C(0,q))
if(o!==p.gj(p))throw A.c(A.a3(p))}return r.charCodeAt(0)==0?r:r}},
S(a,b){return A.hV(this,b,null,A.B(this).h("ac.E"))}}
A.cY.prototype={
gei(){var s=J.cp(this.a),r=this.c
if(r==null||r>s)return s
return r},
geY(){var s=J.cp(this.a),r=this.b
if(r>s)return s
return r},
gj(a){var s,r=J.cp(this.a),q=this.b
if(q>=r)return 0
s=this.c
if(s==null||s>=r)return r-q
return s-q},
C(a,b){var s=this,r=s.geY()+b
if(b<0||r>=s.gei())throw A.c(A.e3(b,s.gj(0),s,null,"index"))
return J.kp(s.a,r)},
S(a,b){var s,r,q=this
A.ae(b,"count")
s=q.b+b
r=q.c
if(r!=null&&s>=r)return new A.cx(q.$ti.h("cx<1>"))
return A.hV(q.a,s,r,q.$ti.c)},
ct(a,b){var s,r,q,p=this,o=p.b,n=p.a,m=J.dD(n),l=m.gj(n),k=p.c
if(k!=null&&k<l)l=k
s=l-o
if(s<=0){n=p.$ti.c
return b?J.lj(0,n):J.li(0,n)}r=A.hr(s,m.C(n,o),b,p.$ti.c)
for(q=1;q<s;++q){r[q]=m.C(n,o+q)
if(m.gj(n)<l)throw A.c(A.a3(p))}return r}}
A.bL.prototype={
gl(){var s=this.d
return s==null?this.$ti.c.a(s):s},
k(){var s,r=this,q=r.a,p=J.dD(q),o=p.gj(q)
if(r.b!==o)throw A.c(A.a3(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.C(q,s);++r.c
return!0}}
A.be.prototype={
gu(a){var s=this.a
return new A.ec(s.gu(s),this.b,A.B(this).h("ec<1,2>"))},
gj(a){var s=this.a
return s.gj(s)},
C(a,b){var s=this.a
return this.b.$1(s.C(s,b))}}
A.cw.prototype={$in:1}
A.ec.prototype={
k(){var s=this,r=s.b
if(r.k()){s.a=s.c.$1(r.gl())
return!0}s.a=null
return!1},
gl(){var s=this.a
return s==null?this.$ti.y[1].a(s):s}}
A.aC.prototype={
gj(a){return J.cp(this.a)},
C(a,b){return this.b.$1(J.kp(this.a,b))}}
A.d1.prototype={
gu(a){return new A.d2(J.ap(this.a),this.b)}}
A.d2.prototype={
k(){var s,r
for(s=this.a,r=this.b;s.k();)if(r.$1(s.gl()))return!0
return!1},
gl(){return this.a.gl()}}
A.aD.prototype={
S(a,b){A.eZ(b,"count")
A.ae(b,"count")
return new A.aD(this.a,this.b+b,A.B(this).h("aD<1>"))},
gu(a){var s=this.a
return new A.et(s.gu(s),this.b)}}
A.bH.prototype={
gj(a){var s=this.a,r=s.gj(s)-this.b
if(r>=0)return r
return 0},
S(a,b){A.eZ(b,"count")
A.ae(b,"count")
return new A.bH(this.a,this.b+b,this.$ti)},
$in:1}
A.et.prototype={
k(){var s,r
for(s=this.a,r=0;r<this.b;++r)s.k()
this.b=0
return s.k()},
gl(){return this.a.gl()}}
A.cx.prototype={
gu(a){return B.J},
gj(a){return 0},
C(a,b){throw A.c(A.a9(b,0,0,"index",null))},
S(a,b){A.ae(b,"count")
return this}}
A.dY.prototype={
k(){return!1},
gl(){throw A.c(A.e5())}}
A.cA.prototype={}
A.dy.prototype={}
A.T.prototype={$r:"+(1,2)",$s:1}
A.dl.prototype={$r:"+basicSupport,supportsReadWriteUnsafe(1,2)",$s:2}
A.dm.prototype={$r:"+controller,sync(1,2)",$s:3}
A.cd.prototype={$r:"+file,outFlags(1,2)",$s:4}
A.eN.prototype={$r:"+result,resultCode(1,2)",$s:5}
A.cT.prototype={}
A.i5.prototype={
W(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.cP.prototype={
i(a){return"Null check operator used on a null value"}}
A.e9.prototype={
i(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.ex.prototype={
i(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.hz.prototype={
i(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.cy.prototype={}
A.dp.prototype={
i(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iK:1}
A.b7.prototype={
i(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.ml(r==null?"unknown":r)+"'"},
gie(){return this},
$C:"$1",
$R:1,
$D:null}
A.fa.prototype={$C:"$0",$R:0}
A.fb.prototype={$C:"$2",$R:2}
A.hW.prototype={}
A.hQ.prototype={
i(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.ml(s)+"'"}}
A.cs.prototype={
X(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.cs))return!1
return this.$_target===b.$_target&&this.a===b.a},
gv(a){return(A.mf(this.a)^A.cR(this.$_target))>>>0},
i(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.en(this.a)+"'")}}
A.eq.prototype={
i(a){return"RuntimeError: "+this.a}}
A.bb.prototype={
gj(a){return this.a},
gcm(){return new A.aA(this,A.B(this).h("aA<1>"))},
gds(){return new A.cF(this,A.B(this).h("cF<1,2>"))},
ae(a){var s,r
if(typeof a=="string"){s=this.b
if(s==null)return!1
return s[a]!=null}else if(typeof a=="number"&&(a&0x3fffffff)===a){r=this.c
if(r==null)return!1
return r[a]!=null}else return this.h8(a)},
h8(a){var s=this.d
if(s==null)return!1
return this.bw(this.cZ(s,a),a)>=0},
a3(a,b){b.cf(0,new A.hp(this))},
n(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.h9(b)},
h9(a){var s,r,q=this.d
if(q==null)return null
s=this.cZ(q,a)
r=this.bw(s,a)
if(r<0)return null
return s[r].b},
q(a,b,c){var s,r,q=this
if(typeof b=="string"){s=q.b
q.cK(s==null?q.b=q.c_():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.cK(r==null?q.c=q.c_():r,b,c)}else q.hb(b,c)},
hb(a,b){var s,r,q,p=this,o=p.d
if(o==null)o=p.d=p.c_()
s=p.cj(a)
r=o[s]
if(r==null)o[s]=[p.bP(a,b)]
else{q=p.bw(r,a)
if(q>=0)r[q].b=b
else r.push(p.bP(a,b))}},
dF(a,b){var s,r,q=this
if(q.ae(a)){s=q.n(0,a)
return s==null?A.B(q).y[1].a(s):s}r=b.$0()
q.q(0,a,r)
return r},
t(a,b){var s=this
if(typeof b=="string")return s.d4(s.b,b)
else if(typeof b=="number"&&(b&0x3fffffff)===b)return s.d4(s.c,b)
else return s.ha(b)},
ha(a){var s,r,q,p,o=this,n=o.d
if(n==null)return null
s=o.cj(a)
r=n[s]
q=o.bw(r,a)
if(q<0)return null
p=r.splice(q,1)[0]
o.da(p)
if(r.length===0)delete n[s]
return p.b},
V(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.bO()}},
cf(a,b){var s=this,r=s.e,q=s.r
while(r!=null){b.$2(r.a,r.b)
if(q!==s.r)throw A.c(A.a3(s))
r=r.c}},
cK(a,b,c){var s=a[b]
if(s==null)a[b]=this.bP(b,c)
else s.b=c},
d4(a,b){var s
if(a==null)return null
s=a[b]
if(s==null)return null
this.da(s)
delete a[b]
return s.b},
bO(){this.r=this.r+1&1073741823},
bP(a,b){var s,r=this,q=new A.hq(a,b)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.d=s
r.f=s.c=q}++r.a
r.bO()
return q},
da(a){var s=this,r=a.d,q=a.c
if(r==null)s.e=q
else r.c=q
if(q==null)s.f=r
else q.d=r;--s.a
s.bO()},
cj(a){return J.a5(a)&1073741823},
cZ(a,b){return a[this.cj(b)]},
bw(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.M(a[r].a,b))return r
return-1},
i(a){return A.ll(this)},
c_(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s}}
A.hp.prototype={
$2(a,b){this.a.q(0,a,b)},
$S(){return A.B(this.a).h("~(1,2)")}}
A.hq.prototype={}
A.aA.prototype={
gj(a){return this.a.a},
gu(a){var s=this.a
return new A.eb(s,s.r,s.e)}}
A.eb.prototype={
gl(){return this.d},
k(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.c(A.a3(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}}}
A.bK.prototype={
gl(){return this.d},
k(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.c(A.a3(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.b
r.c=s.c
return!0}}}
A.cF.prototype={
gj(a){return this.a.a},
gu(a){var s=this.a
return new A.ea(s,s.r,s.e,this.$ti.h("ea<1,2>"))}}
A.ea.prototype={
gl(){var s=this.d
s.toString
return s},
k(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.c(A.a3(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.ai(s.a,s.b,r.$ti.h("ai<1,2>"))
r.c=s.c
return!0}}}
A.ka.prototype={
$1(a){return this.a(a)},
$S:31}
A.kb.prototype={
$2(a,b){return this.a(a,b)},
$S:74}
A.kc.prototype={
$1(a){return this.a(a)},
$S:29}
A.dk.prototype={
i(a){return this.d9(!1)},
d9(a){var s,r,q,p,o,n=this.ek(),m=this.d_(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
o=m[q]
l=a?l+A.lv(o):l+A.r(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
ek(){var s,r=this.$s
while($.jB.length<=r)$.jB.push(null)
s=$.jB[r]
if(s==null){s=this.ef()
$.jB[r]=s}return s},
ef(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=A.t(new Array(l),t.f)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
k[q]=r[s]}}k=A.nw(k,!1,t.K)
k.$flags=3
return k}}
A.eM.prototype={
d_(){return[this.a,this.b]},
X(a,b){if(b==null)return!1
return b instanceof A.eM&&this.$s===b.$s&&J.M(this.a,b.a)&&J.M(this.b,b.b)},
gv(a){return A.ky(this.$s,this.a,this.b,B.f)}}
A.iF.prototype={}
A.bN.prototype={
gA(a){return B.af},
de(a,b,c){A.eT(a,b,c)
return c==null?new Uint8Array(a,b):new Uint8Array(a,b,c)},
$iA:1,
$ib5:1}
A.bM.prototype={$ibM:1}
A.cN.prototype={
ga4(a){if(((a.$flags|0)&2)!==0)return new A.eS(a.buffer)
else return a.buffer},
eC(a,b,c,d){var s=A.a9(b,0,c,d,null)
throw A.c(s)},
cQ(a,b,c,d){if(b>>>0!==b||b>c)this.eC(a,b,c,d)}}
A.eS.prototype={
de(a,b,c){var s=A.ad(this.a,b,c)
s.$flags=3
return s},
$ib5:1}
A.cL.prototype={
gA(a){return B.ag},
$iA:1}
A.bO.prototype={
gj(a){return a.length},
eW(a,b,c,d,e){var s,r,q=a.length
this.cQ(a,b,q,"start")
this.cQ(a,c,q,"end")
if(b>c)throw A.c(A.a9(b,0,c,null,null))
s=c-b
if(e<0)throw A.c(A.U(e,null))
r=d.length
if(r-e<s)throw A.c(A.x("Not enough elements"))
if(e!==0||r!==s)d=d.subarray(e,e+s)
a.set(d,b)},
$ia7:1}
A.cM.prototype={
n(a,b){A.aJ(b,a,a.length)
return a[b]},
q(a,b,c){a.$flags&2&&A.E(a)
A.aJ(b,a,a.length)
a[b]=c},
E(a,b,c,d,e){a.$flags&2&&A.E(a,5)
this.cJ(a,b,c,d,e)},
R(a,b,c,d){return this.E(a,b,c,d,0)},
$in:1,
$ip:1}
A.a8.prototype={
q(a,b,c){a.$flags&2&&A.E(a)
A.aJ(b,a,a.length)
a[b]=c},
E(a,b,c,d,e){a.$flags&2&&A.E(a,5)
if(t.eB.b(d)){this.eW(a,b,c,d,e)
return}this.cJ(a,b,c,d,e)},
R(a,b,c,d){return this.E(a,b,c,d,0)},
$in:1,
$ip:1}
A.ee.prototype={
gA(a){return B.ah},
$iA:1}
A.ef.prototype={
gA(a){return B.ai},
$iA:1}
A.eg.prototype={
gA(a){return B.aj},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1}
A.eh.prototype={
gA(a){return B.ak},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1}
A.ei.prototype={
gA(a){return B.al},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1}
A.ej.prototype={
gA(a){return B.an},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1}
A.ek.prototype={
gA(a){return B.ao},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1}
A.cO.prototype={
gA(a){return B.ap},
gj(a){return a.length},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1}
A.bg.prototype={
gA(a){return B.aq},
gj(a){return a.length},
n(a,b){A.aJ(b,a,a.length)
return a[b]},
$iA:1,
$ibg:1,
$ibj:1}
A.df.prototype={}
A.dg.prototype={}
A.dh.prototype={}
A.di.prototype={}
A.ak.prototype={
h(a){return A.dw(v.typeUniverse,this,a)},
M(a){return A.lQ(v.typeUniverse,this,a)}}
A.eF.prototype={}
A.jO.prototype={
i(a){return A.ab(this.a,null)}}
A.eD.prototype={
i(a){return this.a}}
A.ds.prototype={$iaE:1}
A.iA.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:18}
A.iz.prototype={
$1(a){var s,r
this.a.a=a
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:71}
A.iB.prototype={
$0(){this.a.$0()},
$S:2}
A.iC.prototype={
$0(){this.a.$0()},
$S:2}
A.jM.prototype={
e8(a,b){if(self.setTimeout!=null)self.setTimeout(A.bB(new A.jN(this,b),0),a)
else throw A.c(A.bX("`setTimeout()` not found."))}}
A.jN.prototype={
$0(){this.b.$0()},
$S:0}
A.d3.prototype={
B(a){var s,r=this
if(a==null)a=r.$ti.c.a(a)
if(!r.b)r.a.aQ(a)
else{s=r.a
if(r.$ti.h("v<1>").b(a))s.cP(a)
else s.aR(a)}},
ad(a,b){var s
if(b==null)b=A.cq(a)
s=this.a
if(this.b)s.K(new A.I(a,b))
else s.a2(new A.I(a,b))},
G(a){return this.ad(a,null)},
$ict:1}
A.jW.prototype={
$1(a){return this.a.$2(0,a)},
$S:9}
A.jX.prototype={
$2(a,b){this.a.$2(1,new A.cy(a,b))},
$S:33}
A.k2.prototype={
$2(a,b){this.a(a,b)},
$S:37}
A.I.prototype={
i(a){return A.r(this.a)},
$iF:1,
ga8(){return this.b}}
A.hg.prototype={
$2(a,b){var s=this,r=s.a,q=--r.b
if(r.a!=null){r.a=null
r.d=a
r.c=b
if(q===0||s.c)s.d.K(new A.I(a,b))}else if(q===0&&!s.c){q=r.d
q.toString
r=r.c
r.toString
s.d.K(new A.I(q,r))}},
$S:10}
A.hf.prototype={
$1(a){var s,r,q,p,o,n,m=this,l=m.a,k=--l.b,j=l.a
if(j!=null){J.kY(j,m.b,a)
if(J.M(k,0)){l=m.d
s=A.t([],l.h("o<0>"))
for(q=j,p=q.length,o=0;o<q.length;q.length===p||(0,A.Q)(q),++o){r=q[o]
n=r
if(n==null)n=l.a(n)
J.kZ(s,n)}m.c.aR(s)}}else if(J.M(k,0)&&!m.f){s=l.d
s.toString
l=l.c
l.toString
m.c.K(new A.I(s,l))}},
$S(){return this.d.h("y(0)")}}
A.h9.prototype={
$2(a,b){if(!this.a.b(a))throw A.c(a)
return this.c.$2(a,b)},
$S(){return this.d.h("0/(k,K)")}}
A.ha.prototype={
$1(a){var s,r,q,p,o,n,m=this
if(a===0){s=A.t([],m.c.h("o<0>"))
for(r=m.b,q=r.length,p=0;p<r.length;r.length===q||(0,A.Q)(r),++p){o=r[p]
n=o.b
if(n==null)o.$ti.c.a(n)
s.push(n)}m.a.B(s)}else{s=A.t([],t.gz)
for(r=m.b,q=r.length,p=0;p<r.length;r.length===q||(0,A.Q)(r),++p)s.push(r[p].c)
q=A.t([],m.c.h("o<0?>"))
for(n=r.length,p=0;p<r.length;r.length===n||(0,A.Q)(r),++p)q.push(r[p].b)
m.a.G(new A.cQ(B.b.dv(s,A.pp()),a))}},
$S:4}
A.cQ.prototype={
i(a){var s,r,q="ParallelWaitError",p=this.c
if(p==null){p=this.d
s=p<=1
if(s)return q
return"ParallelWaitError("+p+" errors)"}s=this.d
r=s>1
if(r)s="("+s+" errors)"
else s=""
return q+s+": "+A.r(p.a)},
ga8(){var s=this.c
s=s==null?null:s.b
return s==null?A.F.prototype.ga8.call(this):s}}
A.db.prototype={
f2(a){this.a.aj(new A.j9(this,a),new A.ja(this,a),t.P)}}
A.j9.prototype={
$1(a){this.a.b=a
this.b.$1(0)},
$S(){return this.a.$ti.h("y(1)")}}
A.ja.prototype={
$2(a,b){this.a.c=new A.I(a,b)
this.b.$1(1)},
$S:13}
A.j8.prototype={
$1(a){var s=this.a,r=s.a+=a
if(++s.b===this.b.length)this.c.$1(r)},
$S:4}
A.c3.prototype={
ad(a,b){if((this.a.a&30)!==0)throw A.c(A.x("Future already completed"))
this.K(A.kL(a,b))},
G(a){return this.ad(a,null)},
$ict:1}
A.at.prototype={
B(a){var s=this.a
if((s.a&30)!==0)throw A.c(A.x("Future already completed"))
s.aQ(a)},
L(){return this.B(null)},
K(a){this.a.a2(a)}}
A.D.prototype={
B(a){var s=this.a
if((s.a&30)!==0)throw A.c(A.x("Future already completed"))
s.ar(a)},
L(){return this.B(null)},
K(a){this.a.K(a)}}
A.au.prototype={
hk(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.bi(s,this.d,a.a,t.y,t.K)},
fX(a){var s,r=this.e,q=null,p=t.z,o=t.K,n=a.a,m=this.b.b
if(t.R.b(r))q=m.d5(m,r,n,a.b,p,o,t.l)
else q=m.bi(m,r,n,p,o)
try{p=q
return p}catch(s){if(t.eK.b(A.Z(s))){if((this.c&1)!==0)throw A.c(A.U("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.c(A.U("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.j.prototype={
aj(a,b,c){var s,r,q=$.m
if(q===B.c){if(b!=null&&!t.R.b(b)&&!t.E.b(b))throw A.c(A.b4(b,"onError",u.c))}else{a=q.aU(q,a,c.h("0/"),this.$ti.c)
if(b!=null)b=A.p9(b,q)}s=new A.j($.m,c.h("j<0>"))
r=b==null?1:3
this.aP(new A.au(s,r,a,b,this.$ti.h("@<1>").M(c).h("au<1,2>")))
return s},
b8(a,b){return this.aj(a,null,b)},
d8(a,b,c){var s=new A.j($.m,c.h("j<0>"))
this.aP(new A.au(s,19,a,b,this.$ti.h("@<1>").M(c).h("au<1,2>")))
return s},
J(a){var s=this.$ti,r=$.m,q=new A.j(r,s)
if(r!==B.c)a=r.aA(r,a,t.z)
this.aP(new A.au(q,8,a,null,s.h("au<1,1>")))
return q},
eU(a){this.a=this.a&1|16
this.c=a},
bc(a){this.a=a.a&30|this.a&1
this.c=a.c},
aP(a){var s=this,r=s.a
if(r<=3){a.a=s.c
s.c=a}else{if((r&4)!==0){r=s.c
if((r.a&24)===0){r.aP(a)
return}s.bc(r)}r=s.b
r.aC(r,new A.jb(s,a))}},
d3(a){var s,r,q,p,o,n=this,m={}
m.a=a
if(a==null)return
s=n.a
if(s<=3){r=n.c
n.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){s=n.c
if((s.a&24)===0){s.d3(a)
return}n.bc(s)}m.a=n.bh(a)
s=n.b
s.aC(s,new A.jg(m,n))}},
aV(){var s=this.c
this.c=null
return this.bh(s)},
bh(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
ar(a){var s,r=this
if(r.$ti.h("v<1>").b(a))A.je(a,r,!0)
else{s=r.aV()
r.a=8
r.c=a
A.bq(r,s)}},
aR(a){var s=this,r=s.aV()
s.a=8
s.c=a
A.bq(s,r)},
ee(a){var s,r=this
if((a.a&16)!==0&&r.b.ax!=a.b.ax)return
s=r.aV()
r.bc(a)
A.bq(r,s)},
K(a){var s=this.aV()
this.eU(a)
A.bq(this,s)},
ed(a,b){this.K(new A.I(a,b))},
aQ(a){if(this.$ti.h("v<1>").b(a)){this.cP(a)
return}this.cN(a)},
cN(a){var s
this.a^=2
s=this.b
s.aC(s,new A.jd(this,a))},
cP(a){A.je(a,this,!1)
return},
a2(a){var s
this.a^=2
s=this.b
s.aC(s,new A.jc(this,a))},
$iv:1}
A.jb.prototype={
$0(){A.bq(this.a,this.b)},
$S:0}
A.jg.prototype={
$0(){A.bq(this.b,this.a.a)},
$S:0}
A.jf.prototype={
$0(){A.je(this.a.a,this.b,!0)},
$S:0}
A.jd.prototype={
$0(){this.a.aR(this.b)},
$S:0}
A.jc.prototype={
$0(){this.a.K(this.b)},
$S:0}
A.jj.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
p=q.b.b
j=p.aW(p,q.d,t.z)}catch(o){s=A.Z(o)
r=A.X(o)
if(k.c&&k.b.a.c.a===s){q=k.a
q.c=k.b.a.c}else{q=s
p=r
if(p==null)p=A.cq(q)
n=k.a
n.c=new A.I(q,p)
q=n}q.b=!0
return}if(j instanceof A.j&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=j.c
q.b=!0}return}if(j instanceof A.j){m=k.b.a
l=new A.j(m.b,m.$ti)
j.aj(new A.jk(l,m),new A.jl(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.jk.prototype={
$1(a){this.a.ee(this.b)},
$S:18}
A.jl.prototype={
$2(a,b){this.a.K(new A.I(a,b))},
$S:13}
A.ji.prototype={
$0(){var s,r,q,p,o,n,m
try{q=this.a
p=q.a
o=p.b.b
n=p.$ti
q.c=o.bi(o,p.d,this.b,n.h("2/"),n.c)}catch(m){s=A.Z(m)
r=A.X(m)
q=s
p=r
if(p==null)p=A.cq(q)
o=this.a
o.c=new A.I(q,p)
o.b=!0}},
$S:0}
A.jh.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=l.a.a.c
p=l.b
if(p.a.hk(s)&&p.a.e!=null){p.c=p.a.fX(s)
p.b=!1}}catch(o){r=A.Z(o)
q=A.X(o)
p=l.a.a.c
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.cq(p)
m=l.b
m.c=new A.I(p,n)
p=m}p.b=!0}},
$S:0}
A.ey.prototype={}
A.N.prototype={
gj(a){var s={},r=new A.j($.m,t.B)
s.a=0
this.I(new A.hT(s,this),!0,new A.hU(s,r),r.gcU())
return r},
ga5(a){var s=new A.j($.m,A.B(this).h("j<N.T>")),r=this.I(null,!0,new A.hR(s),s.gcU())
r.dD(new A.hS(this,r,s))
return s}}
A.hT.prototype={
$1(a){++this.a.a},
$S(){return A.B(this.b).h("~(N.T)")}}
A.hU.prototype={
$0(){this.b.ar(this.a.a)},
$S:0}
A.hR.prototype={
$0(){var s,r=A.lB(),q=new A.ar("No element")
A.eo(q,r)
s=A.eV(q,r)
if(s==null)s=new A.I(q,r)
this.a.K(s)},
$S:0}
A.hS.prototype={
$1(a){A.oC(this.b,this.c,a)},
$S(){return A.B(this.a).h("~(N.T)")}}
A.bt.prototype={
geK(){if((this.b&8)===0)return this.a
return this.a.gca()},
aS(){var s,r=this
if((r.b&8)===0){s=r.a
return s==null?r.a=new A.dj():s}s=r.a.gca()
return s},
gO(){var s=this.a
return(this.b&8)!==0?s.gca():s},
a9(){if((this.b&4)!==0)return new A.ar("Cannot add event after closing")
return new A.ar("Cannot add event while adding a stream")},
cW(){var s=this.c
if(s==null)s=this.c=(this.b&2)!==0?$.cn():new A.j($.m,t.D)
return s},
F(a,b){var s=this,r=s.b
if(r>=4)throw A.c(s.a9())
if((r&1)!==0)s.aa(b)
else if((r&3)===0)s.aS().F(0,new A.aY(b))},
dd(a,b){var s,r,q=this
if(q.b>=4)throw A.c(q.a9())
s=A.kL(a,b)
a=s.a
b=s.b
r=q.b
if((r&1)!==0)q.aY(a,b)
else if((r&3)===0)q.aS().F(0,new A.d5(a,b))},
f5(a){return this.dd(a,null)},
m(){var s=this,r=s.b
if((r&4)!==0)return s.cW()
if(r>=4)throw A.c(s.a9())
r=s.b=r|4
if((r&1)!==0)s.aX()
else if((r&3)===0)s.aS().F(0,B.k)
return s.cW()},
d7(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i=this
if((i.b&3)!==0)throw A.c(A.x("Stream has already been listened to."))
s=A.B(i)
r=$.m
q=d?1:0
p=b!=null?32:0
o=A.kF(r,a,s.c)
n=A.lF(r,b)
m=c==null?A.m5():c
l=new A.c7(i,o,n,r.aA(r,m,t.H),r,q|p,s.h("c7<1>"))
k=i.geK()
if(((i.b|=1)&8)!==0){j=i.a
j.sca(l)
j.aI()}else i.a=l
l.eV(k)
l.bX(new A.jI(i))
return l},
eP(a){var s,r,q,p,o,n,m,l=this,k=null
if((l.b&8)!==0)k=l.a.p()
l.a=null
l.b=l.b&4294967286|2
s=l.r
if(s!=null)if(k==null)try{r=s.$0()
if(r instanceof A.j)k=r}catch(o){q=A.Z(o)
p=A.X(o)
n=new A.j($.m,t.D)
n.a2(new A.I(q,p))
k=n}else k=k.J(s)
m=new A.jH(l)
if(k!=null)k=k.J(m)
else m.$0()
return k}}
A.jI.prototype={
$0(){A.kP(this.a.d)},
$S:0}
A.jH.prototype={
$0(){var s=this.a.c
if(s!=null&&(s.a&30)===0)s.aQ(null)},
$S:0}
A.eR.prototype={
aa(a){this.gO().aq(a)},
aY(a,b){this.gO().aO(a,b)},
aX(){this.gO().cR()}}
A.ez.prototype={
aa(a){this.gO().ap(new A.aY(a))},
aY(a,b){this.gO().ap(new A.d5(a,b))},
aX(){this.gO().ap(B.k)}}
A.c1.prototype={}
A.ce.prototype={}
A.c6.prototype={
gv(a){return(A.cR(this.a)^892482866)>>>0},
X(a,b){if(b==null)return!1
if(this===b)return!0
return b instanceof A.c6&&b.a===this.a}}
A.c7.prototype={
c1(){return this.w.eP(this)},
aw(){var s=this.w
if((s.b&8)!==0)s.a.bE()
A.kP(s.e)},
az(){var s=this.w
if((s.b&8)!==0)s.a.aI()
A.kP(s.f)}}
A.aa.prototype={
eV(a){var s=this
if(a==null)return
s.r=a
if(a.c!=null){s.e=(s.e|128)>>>0
a.ba(s)}},
dD(a){this.a=A.kF(this.d,a,A.B(this).h("aa.T"))},
bF(a){var s,r=this,q=r.e
if((q&8)!==0)return
r.e=(q+256|4)>>>0
if(a!=null)a.J(r.ghs())
if(q<256){s=r.r
if(s!=null)if(s.a===1)s.a=3}if((q&4)===0&&(r.e&64)===0)r.bX(r.gc2())},
bE(){return this.bF(null)},
aI(){var s=this,r=s.e
if((r&8)!==0)return
if(r>=256){r=s.e=r-256
if(r<256)if((r&128)!==0&&s.r.c!=null)s.r.ba(s)
else{r=(r&4294967291)>>>0
s.e=r
if((r&64)===0)s.bX(s.gc3())}}},
p(){var s=this,r=(s.e&4294967279)>>>0
s.e=r
if((r&8)===0)s.bQ()
r=s.f
return r==null?$.cn():r},
bQ(){var s,r=this,q=r.e=(r.e|8)>>>0
if((q&128)!==0){s=r.r
if(s.a===1)s.a=3}if((q&64)===0)r.r=null
r.f=r.c1()},
aq(a){var s=this.e
if((s&8)!==0)return
if(s<64)this.aa(a)
else this.ap(new A.aY(a))},
aO(a,b){var s
if(t.C.b(a))A.eo(a,b)
s=this.e
if((s&8)!==0)return
if(s<64)this.aY(a,b)
else this.ap(new A.d5(a,b))},
cR(){var s=this,r=s.e
if((r&8)!==0)return
r=(r|2)>>>0
s.e=r
if(r<64)s.aX()
else s.ap(B.k)},
aw(){},
az(){},
c1(){return null},
ap(a){var s,r=this,q=r.r
if(q==null)q=r.r=new A.dj()
q.F(0,a)
s=r.e
if((s&128)===0){s=(s|128)>>>0
r.e=s
if(s<256)q.ba(r)}},
aa(a){var s=this,r=s.e
s.e=(r|64)>>>0
s.d.cs(s.a,a,A.B(s).h("aa.T"))
s.e=(s.e&4294967231)>>>0
s.bR((r&4)!==0)},
aY(a,b){var s,r=this,q=r.e,p=new A.iE(r,a,b)
if((q&1)!==0){r.e=(q|16)>>>0
r.bQ()
s=r.f
if(s!=null&&s!==$.cn())s.J(p)
else p.$0()}else{p.$0()
r.bR((q&4)!==0)}},
aX(){var s,r=this,q=new A.iD(r)
r.bQ()
r.e=(r.e|16)>>>0
s=r.f
if(s!=null&&s!==$.cn())s.J(q)
else q.$0()},
bX(a){var s=this,r=s.e
s.e=(r|64)>>>0
a.$0()
s.e=(s.e&4294967231)>>>0
s.bR((r&4)!==0)},
bR(a){var s,r,q=this,p=q.e
if((p&128)!==0&&q.r.c==null){p=q.e=(p&4294967167)>>>0
s=!1
if((p&4)!==0)if(p<256){s=q.r
s=s==null?null:s.c==null
s=s!==!1}if(s){p=(p&4294967291)>>>0
q.e=p}}for(;;a=r){if((p&8)!==0){q.r=null
return}r=(p&4)!==0
if(a===r)break
q.e=(p^64)>>>0
if(r)q.aw()
else q.az()
p=(q.e&4294967231)>>>0
q.e=p}if((p&128)!==0&&p<256)q.r.ba(q)},
$iaf:1}
A.iE.prototype={
$0(){var s,r,q,p=this.a,o=p.e
if((o&8)!==0&&(o&16)===0)return
p.e=(o|64)>>>0
s=p.b
o=this.b
r=t.K
q=p.d
if(t.da.b(s))q.hw(s,o,this.c,r,t.l)
else q.cs(s,o,r)
p.e=(p.e&4294967231)>>>0},
$S:0}
A.iD.prototype={
$0(){var s=this.a,r=s.e
if((r&16)===0)return
s.e=(r|74)>>>0
s.d.dI(s.c)
s.e=(s.e&4294967231)>>>0},
$S:0}
A.dq.prototype={
I(a,b,c,d){return this.a.d7(a,d,c,b===!0)},
b5(a,b,c){return this.I(a,null,b,c)}}
A.eC.prototype={
gai(){return this.a},
sai(a){return this.a=a}}
A.aY.prototype={
cq(a){a.aa(this.b)}}
A.d5.prototype={
cq(a){a.aY(this.b,this.c)}}
A.j0.prototype={
cq(a){a.aX()},
gai(){return null},
sai(a){throw A.c(A.x("No events after a done."))}}
A.dj.prototype={
ba(a){var s=this,r=s.a
if(r===1)return
if(r>=1){s.a=1
return}A.pR(new A.jA(s,a))
s.a=1},
F(a,b){var s=this,r=s.c
if(r==null)s.b=s.c=b
else{r.sai(b)
s.c=b}}}
A.jA.prototype={
$0(){var s,r,q=this.a,p=q.a
q.a=0
if(p===3)return
s=q.b
r=s.gai()
q.b=r
if(r==null)q.c=null
s.cq(this.b)},
$S:0}
A.bu.prototype={
gl(){if(this.c)return this.b
return null},
k(){var s,r=this,q=r.a
if(q!=null){if(r.c){s=new A.j($.m,t.k)
r.b=s
r.c=!1
q.aI()
return s}throw A.c(A.x("Already waiting for next."))}return r.eB()},
eB(){var s,r,q=this,p=q.b
if(p!=null){s=new A.j($.m,t.k)
q.b=s
r=p.I(q.geE(),!0,q.geG(),q.geI())
if(q.b!=null)q.a=r
return s}return $.mn()},
p(){var s=this,r=s.a,q=s.b
s.b=null
if(r!=null){s.a=null
if(!s.c)q.aQ(!1)
else s.c=!1
return r.p()}return $.cn()},
eF(a){var s,r,q=this
if(q.a==null)return
s=q.b
q.b=a
q.c=!0
s.ar(!0)
if(q.c){r=q.a
if(r!=null)r.bE()}},
eJ(a,b){var s=this,r=s.a,q=s.b
s.b=s.a=null
if(r!=null)q.K(new A.I(a,b))
else q.a2(new A.I(a,b))},
eH(){var s=this,r=s.a,q=s.b
s.b=s.a=null
if(r!=null)q.aR(!1)
else q.cN(!1)}}
A.aH.prototype={
I(a,b,c,d){var s=null,r=new A.de(s,s,s,s,this.$ti.h("de<1>"))
r.d=new A.jy(this,r)
return r.d7(a,d,c,b===!0)},
b5(a,b,c){return this.I(a,null,b,c)},
ah(a){return this.I(a,null,null,null)}}
A.jy.prototype={
$0(){this.a.b.$1(this.b)},
$S:0}
A.de.prototype={
f8(a){var s=this.b
if(s>=4)throw A.c(this.a9())
if((s&1)!==0)this.gO().aq(a)},
$ibf:1}
A.jY.prototype={
$0(){return this.a.ar(this.b)},
$S:0}
A.d9.prototype={
I(a,b,c,d){var s=this.$ti,r=$.m,q=b===!0?1:0,p=d!=null?32:0,o=A.kF(r,a,s.y[1]),n=A.lF(r,d),m=c==null?A.m5():c
s=new A.ca(this,o,n,r.aA(r,m,t.H),r,q|p,s.h("ca<1,2>"))
s.x=this.a.b5(s.geq(),s.geu(),s.gew())
return s},
b5(a,b,c){return this.I(a,null,b,c)}}
A.ca.prototype={
aq(a){if((this.e&2)!==0)return
this.e1(a)},
aO(a,b){if((this.e&2)!==0)return
this.e2(a,b)},
aw(){var s=this.x
if(s!=null)s.bE()},
az(){var s=this.x
if(s!=null)s.aI()},
c1(){var s=this.x
if(s!=null){this.x=null
return s.p()}return null},
er(a){this.w.es(a,this)},
ex(a,b){this.aO(a,b)},
ev(){this.cR()}}
A.br.prototype={
es(a,b){var s,r,q,p,o,n,m=null
try{m=this.b.$1(a)}catch(q){s=A.Z(q)
r=A.X(q)
p=s
o=r
n=A.eV(p,o)
if(n!=null){p=n.a
o=n.b}b.aO(p,o)
return}b.aq(m)}}
A.jV.prototype={}
A.jU.prototype={}
A.aW.prototype={
dI(a){var s,r,q,p,o=this
try{q=o.aW(o,a,t.H)
return q}catch(p){s=A.Z(p)
r=A.X(p)
o.Z(o,s,r)}},
cs(a,b,c){var s,r,q,p,o=this
try{q=o.bi(o,a,b,t.H,c)
return q}catch(p){s=A.Z(p)
r=A.X(p)
o.Z(o,s,r)}},
hw(a,b,c,d,e){var s,r,q,p,o=this
try{q=o.d5(o,a,b,c,t.H,d,e)
return q}catch(p){s=A.Z(p)
r=A.X(p)
o.Z(o,s,r)}},
fa(a,b){return new A.ix(this,this.aA(this,a,b),b)},
cd(a){return new A.iw(this,this.aA(this,a,t.H))},
di(a,b){return new A.iy(this,this.aU(this,a,t.H,b),b)},
gT(){var s=this.a
s=s==null?null:s.b
return s==null?$.mF():s},
Z(a,b,c){var s,r,q,p,o,n,m,l=this.ax
if(l==null){A.pb(b,c)
return}s=l.a
n=s.a
n.toString
r=n
q=$.m
try{$.m=r
n=s.gT()
l.b.$5(s,n,a,b,c)
$.m=q}catch(m){p=A.Z(m)
o=A.X(m)
$.m=q
n=b===p?c:o
r.Z(s,p,n)}},
en(a,b,c){var s,r,q=this.at
if(q==null)return A.pa(a,b,c)
s=q.a
r=s.gT()
return q.b.$5(s,r,a,b,c)},
aW(a,b,c){var s,r,q,p=this.c
if(p==null){r=$.m
if(r===a)return b.$0()
s=r
$.m=a
try{r=b.$0()
return r}finally{$.m=s}}q=p.a
r=q.gT()
return p.b.$1$4(q,r,a,b,c)},
bi(a,b,c,d,e){var s,r,q,p=this.d
if(p==null){r=$.m
if(r===a)return b.$1(c)
s=r
$.m=a
try{r=b.$1(c)
return r}finally{$.m=s}}q=p.a
r=q.gT()
return p.b.$2$5(q,r,a,b,c,d,e)},
d5(a,b,c,d,e,f,g){var s,r,q,p=this.e
if(p==null){r=$.m
if(r===a)return b.$2(c,d)
s=r
$.m=a
try{r=b.$2(c,d)
return r}finally{$.m=s}}q=p.a
r=q.gT()
return p.b.$3$6(q,r,a,b,c,d,e,f,g)},
aA(a,b,c){var s,r,q=this.f
if(q==null)return b
s=q.a
r=s.gT()
return q.b.$1$4(s,r,a,b,c)},
aU(a,b,c,d){var s,r,q=this.r
if(q==null)return b
s=q.a
r=s.gT()
return q.b.$2$4(s,r,a,b,c,d)},
bg(a,b,c,d,e){var s,r,q=this.w
if(q==null)return b
s=q.a
r=s.gT()
return q.b.$3$4(s,r,a,b,c,d,e)},
ej(a,b,c){var s,r,q=this.x
if(q==null)return null
s=q.a
r=s.gT()
return q.b.$5(s,r,a,b,c)},
aC(a,b){var s,r,q=this.y
if(q==null){A.kO(a,b)
return}s=q.a
r=s.gT()
q.b.$4(s,r,a,b)}}
A.ix.prototype={
$0(){var s=this.a
return s.aW(s,this.b,this.c)},
$S(){return this.c.h("0()")}}
A.iw.prototype={
$0(){return this.a.dI(this.b)},
$S:0}
A.iy.prototype={
$1(a){return this.a.cs(this.b,a,this.c)},
$S(){return this.c.h("~(0)")}}
A.c0.prototype={}
A.k1.prototype={
$0(){A.n7(this.a,this.b)},
$S:0}
A.iv.prototype={}
A.dd.prototype={
gu(a){var s=this,r=new A.cc(s,s.r,s.$ti.h("cc<1>"))
r.c=s.e
return r},
gj(a){return this.a},
dk(a,b){var s,r
if(b!=="__proto__"){s=this.b
if(s==null)return!1
return s[b]!=null}else{r=this.eg(b)
return r}},
eg(a){var s=this.d
if(s==null)return!1
return this.bW(s[B.h.gv(a)&1073741823],a)>=0},
F(a,b){var s,r,q=this
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.cM(s==null?q.b=A.kG():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.cM(r==null?q.c=A.kG():r,b)}else return q.ea(b)},
ea(a){var s,r,q=this,p=q.d
if(p==null)p=q.d=A.kG()
s=J.a5(a)&1073741823
r=p[s]
if(r==null)p[s]=[q.c0(a)]
else{if(q.bW(r,a)>=0)return!1
r.push(q.c0(a))}return!0},
t(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.cS(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.cS(s.c,b)
else return s.c6(b)},
c6(a){var s,r,q,p,o=this.d
if(o==null)return!1
s=J.a5(a)&1073741823
r=o[s]
q=this.bW(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete o[s]
this.cT(p)
return!0},
V(a){var s=this
if(s.a>0){s.b=s.c=s.d=s.e=s.f=null
s.a=0
s.bZ()}},
cM(a,b){if(a[b]!=null)return!1
a[b]=this.c0(b)
return!0},
cS(a,b){var s
if(a==null)return!1
s=a[b]
if(s==null)return!1
this.cT(s)
delete a[b]
return!0},
bZ(){this.r=this.r+1&1073741823},
c0(a){var s,r=this,q=new A.jx(a)
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.bZ()
return q},
cT(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.bZ()},
bW(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.M(a[r].a,b))return r
return-1}}
A.jx.prototype={}
A.cc.prototype={
gl(){var s=this.d
return s==null?this.$ti.c.a(s):s},
k(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.c(A.a3(q))
else if(r==null){s.d=null
return!1}else{s.d=r.a
s.c=r.b
return!0}}}
A.bd.prototype={
gu(a){var s=this
return new A.eJ(s,s.a,s.c,s.$ti.h("eJ<1>"))},
gj(a){return this.b},
V(a){var s,r,q,p=this;++p.a
if(p.b===0)return
s=p.c
s.toString
r=s
do{q=r.b
q.toString
r.b=r.c=r.a=null
if(q!==s){r=q
continue}else break}while(!0)
p.c=null
p.b=0},
ga5(a){var s
if(this.b===0)throw A.c(A.x("No such element"))
s=this.c
s.toString
return s},
gcn(a){var s
if(this.b===0)throw A.c(A.x("No such element"))
s=this.c.c
s.toString
return s},
gaH(a){return this.b===0},
bf(a,b,c){var s,r,q=this
if(b.a!=null)throw A.c(A.x("LinkedListEntry is already in a LinkedList"));++q.a
b.a=q
s=q.b
if(s===0){b.b=b
q.c=b.c=b
q.b=s+1
return}r=a.c
r.toString
b.c=r
b.b=a
a.c=r.b=b
q.b=s+1},
c8(a){var s,r,q=this;++q.a
s=a.b
s.c=a.c
a.c.b=s
r=--q.b
a.a=a.b=a.c=null
if(r===0)q.c=null
else if(a===q.c)q.c=s}}
A.eJ.prototype={
gl(){var s=this.c
return s==null?this.$ti.c.a(s):s},
k(){var s=this,r=s.a
if(s.b!==r.a)throw A.c(A.a3(s))
if(r.b!==0)r=s.e&&s.d===r.ga5(0)
else r=!0
if(r){s.c=null
return!1}s.e=!0
r=s.d
s.c=r
s.d=r.b
return!0}}
A.V.prototype={
gb6(){var s=this.a
if(s==null||this===s.ga5(0))return null
return this.c}}
A.q.prototype={
gu(a){return new A.bL(a,this.gj(a),A.b1(a).h("bL<q.E>"))},
C(a,b){return this.n(a,b)},
dB(a,b,c){return new A.aC(a,b,A.b1(a).h("@<q.E>").M(c).h("aC<1,2>"))},
S(a,b){return A.hV(a,b,null,A.b1(a).h("q.E"))},
du(a,b,c,d){var s,r=d==null?A.b1(a).h("q.E").a(d):d
A.bQ(b,c,this.gj(a))
for(s=b;s<c;++s)this.q(a,s,r)},
E(a,b,c,d,e){var s,r,q,p
A.bQ(b,c,this.gj(a))
s=c-b
if(s===0)return
A.ae(e,"skipCount")
if(t.j.b(d)){r=e
q=d}else{q=J.kq(d,e).ct(0,!1)
r=0}if(r+s>q.length)throw A.c(A.lh())
if(r<b)for(p=s-1;p>=0;--p)this.q(a,b+p,q[r+p])
else for(p=0;p<s;++p)this.q(a,b+p,q[r+p])},
R(a,b,c,d){return this.E(a,b,c,d,0)},
aL(a,b,c){this.R(a,b,b+c.length,c)},
i(a){return A.hm(a,"[","]")},
$in:1,
$ip:1}
A.cJ.prototype={
cf(a,b){var s,r,q,p
for(s=this.gcm(),s=s.gu(s),r=A.B(this).y[1];s.k();){q=s.gl()
p=this.n(0,q)
b.$2(q,p==null?r.a(p):p)}},
gds(){var s=this.gcm()
return A.nx(s,new A.ht(this),A.B(s).h("u.E"),A.B(this).h("ai<1,2>"))},
gj(a){var s=this.gcm()
return s.gj(s)},
i(a){return A.ll(this)},
$ihs:1}
A.ht.prototype={
$1(a){var s=this.a,r=s.n(0,a)
if(r==null)r=A.B(s).y[1].a(r)
return new A.ai(a,r,A.B(s).h("ai<1,2>"))},
$S(){return A.B(this.a).h("ai<1,2>(1)")}}
A.hu.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.r(a)
r.a=(r.a+=s)+": "
s=A.r(b)
r.a+=s},
$S:35}
A.cH.prototype={
gu(a){var s=this
return new A.eK(s,s.c,s.d,s.b,s.$ti.h("eK<1>"))},
gaH(a){return this.b===this.c},
gj(a){return(this.c-this.b&this.a.length-1)>>>0},
C(a,b){var s=this,r=s.gj(0)
if(0>b||b>=r)A.w(A.e3(b,r,s,null,"index"))
r=s.a
r=r[(s.b+b&r.length-1)>>>0]
return r==null?s.$ti.c.a(r):r},
t(a,b){var s,r=this
for(s=r.b;s!==r.c;s=(s+1&r.a.length-1)>>>0)if(J.M(r.a[s],b)){r.c6(s);++r.d
return!0}return!1},
i(a){return A.hm(this,"{","}")},
c6(a){var s,r,q,p=this,o=p.a,n=o.length-1,m=p.b,l=p.c
if((a-m&n)>>>0<(l-a&n)>>>0){for(s=a;s!==m;s=r){r=(s-1&n)>>>0
o[s]=o[r]}o[m]=null
p.b=(m+1&n)>>>0
return(a+1&n)>>>0}else{m=p.c=(l-1&n)>>>0
for(s=a;s!==m;s=q){q=(s+1&n)>>>0
o[s]=o[q]}o[m]=null
return a}}}
A.eK.prototype={
gl(){var s=this.e
return s==null?this.$ti.c.a(s):s},
k(){var s,r=this,q=r.a
if(r.c!==q.d)A.w(A.a3(q))
s=r.d
if(s===r.b){r.e=null
return!1}q=q.a
r.e=q[s]
r.d=(s+1&q.length-1)>>>0
return!0}}
A.bR.prototype={
a3(a,b){var s
for(s=J.ap(b);s.k();)this.F(0,s.gl())},
i(a){return A.hm(this,"{","}")},
S(a,b){return A.lz(this,b,this.$ti.c)},
C(a,b){var s,r,q,p=this
A.ae(b,"index")
s=A.o2(p,p.r,p.$ti.c)
for(r=b;s.k();){if(r===0){q=s.d
return q==null?s.$ti.c.a(q):q}--r}throw A.c(A.e3(b,b-r,p,null,"index"))},
$in:1,
$iaR:1}
A.dn.prototype={}
A.jR.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:true})
return s}catch(r){}return null},
$S:21}
A.jQ.prototype={
$0(){var s,r
try{s=new TextDecoder("utf-8",{fatal:false})
return s}catch(r){}return null},
$S:21}
A.dO.prototype={}
A.dQ.prototype={}
A.h4.prototype={}
A.i7.prototype={
dq(a){return new A.cf(!1).bd(a,0,null,!0)}}
A.i8.prototype={
af(a){var s,r,q,p=A.bQ(0,null,a.length)
if(p===0)return new Uint8Array(0)
s=p*3
r=new Uint8Array(s)
q=new A.jS(r)
if(q.em(a,0,p)!==p)q.cb()
return new Uint8Array(r.subarray(0,A.oE(0,q.b,s)))}}
A.jS.prototype={
cb(){var s=this,r=s.c,q=s.b,p=s.b=q+1
r.$flags&2&&A.E(r)
r[q]=239
q=s.b=p+1
r[p]=191
s.b=q+1
r[q]=189},
f3(a,b){var s,r,q,p,o=this
if((b&64512)===56320){s=65536+((a&1023)<<10)|b&1023
r=o.c
q=o.b
p=o.b=q+1
r.$flags&2&&A.E(r)
r[q]=s>>>18|240
q=o.b=p+1
r[p]=s>>>12&63|128
p=o.b=q+1
r[q]=s>>>6&63|128
o.b=p+1
r[p]=s&63|128
return!0}else{o.cb()
return!1}},
em(a,b,c){var s,r,q,p,o,n,m,l,k=this
if(b!==c&&(a.charCodeAt(c-1)&64512)===55296)--c
for(s=k.c,r=s.$flags|0,q=s.length,p=b;p<c;++p){o=a.charCodeAt(p)
if(o<=127){n=k.b
if(n>=q)break
k.b=n+1
r&2&&A.E(s)
s[n]=o}else{n=o&64512
if(n===55296){if(k.b+4>q)break
m=p+1
if(k.f3(o,a.charCodeAt(m)))p=m}else if(n===56320){if(k.b+3>q)break
k.cb()}else if(o<=2047){n=k.b
l=n+1
if(l>=q)break
k.b=l
r&2&&A.E(s)
s[n]=o>>>6|192
k.b=l+1
s[l]=o&63|128}else{n=k.b
if(n+2>=q)break
l=k.b=n+1
r&2&&A.E(s)
s[n]=o>>>12|224
n=k.b=l+1
s[l]=o>>>6&63|128
k.b=n+1
s[n]=o&63|128}}}return p}}
A.cf.prototype={
bd(a,b,c,d){var s,r,q,p,o,n,m=this,l=A.bQ(b,c,a.length)
if(b===l)return""
if(a instanceof Uint8Array){s=a
r=s
q=0}else{r=A.om(a,b,l)
l-=b
q=b
b=0}if(l-b>=15){p=m.a
o=A.ol(p,r,b,l)
if(o!=null){if(!p)return o
if(o.indexOf("\ufffd")<0)return o}}o=m.bT(r,b,l,!0)
p=m.b
if((p&1)!==0){n=A.on(p)
m.b=0
throw A.c(A.nd(n,a,q+m.c))}return o},
bT(a,b,c,d){var s,r,q=this
if(c-b>1000){s=B.a.P(b+c,2)
r=q.bT(a,b,s,!1)
if((q.b&1)!==0)return r
return r+q.bT(a,s,c,d)}return q.ff(a,b,c,d)},
ff(a,b,c,d){var s,r,q,p,o,n,m,l=this,k=65533,j=l.b,i=l.c,h=new A.cX(""),g=b+1,f=a[b]
A:for(s=l.a;;){for(;;g=p){r="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFGGGGGGGGGGGGGGGGHHHHHHHHHHHHHHHHHHHHHHHHHHHIHHHJEEBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKCCCCCCCCCCCCDCLONNNMEEEEEEEEEEE".charCodeAt(f)&31
i=j<=32?f&61694>>>r:(f&63|i<<6)>>>0
j=" \x000:XECCCCCN:lDb \x000:XECCCCCNvlDb \x000:XECCCCCN:lDb AAAAA\x00\x00\x00\x00\x00AAAAA00000AAAAA:::::AAAAAGG000AAAAA00KKKAAAAAG::::AAAAA:IIIIAAAAA000\x800AAAAA\x00\x00\x00\x00 AAAAA".charCodeAt(j+r)
if(j===0){q=A.bi(i)
h.a+=q
if(g===c)break A
break}else if((j&1)!==0){if(s)switch(j){case 69:case 67:q=A.bi(k)
h.a+=q
break
case 65:q=A.bi(k)
h.a+=q;--g
break
default:q=A.bi(k)
h.a=(h.a+=q)+q
break}else{l.b=j
l.c=g-1
return""}j=0}if(g===c)break A
p=g+1
f=a[g]}p=g+1
f=a[g]
if(f<128){for(;;){if(!(p<c)){o=c
break}n=p+1
f=a[p]
if(f>=128){o=n-1
p=n
break}p=n}if(o-g<20)for(m=g;m<o;++m){q=A.bi(a[m])
h.a+=q}else{q=A.nJ(a,g,o)
h.a+=q}if(o===c)break A
g=p}else g=p}if(d&&j>32)if(s){s=A.bi(k)
h.a+=s}else{l.b=77
l.c=c
return""}l.b=j
l.c=i
s=h.a
return s.charCodeAt(0)==0?s:s}}
A.eE.prototype={
df(a,b,c){var s=this.a
if(s!=null)s.register(a,b,c)},
dr(a){var s=this.a
if(s!=null)s.unregister(a)}}
A.dV.prototype={
X(a,b){var s
if(b==null)return!1
s=!1
if(b instanceof A.dV)if(this.a===b.a)s=this.b===b.b
return s},
gv(a){return A.ky(this.a,this.b,B.f,B.f)},
ac(a,b){var s=B.a.ac(this.a,b.a)
if(s!==0)return s
return B.a.ac(this.b,b.b)},
i(a){var s=this,r=A.n2(A.lu(s)),q=A.dW(A.ls(s)),p=A.dW(A.lp(s)),o=A.dW(A.lq(s)),n=A.dW(A.lr(s)),m=A.dW(A.lt(s)),l=A.l8(A.nB(s)),k=s.b,j=k===0?"":A.l8(k)
return r+"-"+q+"-"+p+" "+o+":"+n+":"+m+"."+l+j}}
A.dX.prototype={
X(a,b){if(b==null)return!1
return b instanceof A.dX&&this.a===b.a},
gv(a){return B.a.gv(this.a)},
ac(a,b){return B.a.ac(this.a,b.a)},
i(a){var s,r,q,p,o,n=this.a,m=B.a.P(n,36e8),l=n%36e8
if(n<0){m=0-m
n=0-l
s="-"}else{n=l
s=""}r=B.a.P(n,6e7)
n%=6e7
q=r<10?"0":""
p=B.a.P(n,1e6)
o=p<10?"0":""
return s+m+":"+q+r+":"+o+p+"."+B.h.hq(B.a.i(n%1e6),6,"0")}}
A.j1.prototype={
i(a){return this.Y()}}
A.F.prototype={
ga8(){return A.nA(this)}}
A.dG.prototype={
i(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.h6(s)
return"Assertion failed"}}
A.aE.prototype={}
A.ah.prototype={
gbV(){return"Invalid argument"+(!this.a?"(s)":"")},
gbU(){return""},
i(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+A.r(p),n=s.gbV()+q+o
if(!s.a)return n
return n+s.gbU()+": "+A.h6(s.gck())},
gck(){return this.b}}
A.bP.prototype={
gck(){return this.b},
gbV(){return"RangeError"},
gbU(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.r(q):""
else if(q==null)s=": Not greater than or equal to "+A.r(r)
else if(q>r)s=": Not in inclusive range "+A.r(r)+".."+A.r(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.r(r)
return s}}
A.cB.prototype={
gck(){return this.b},
gbV(){return"RangeError"},
gbU(){if(this.b<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gj(a){return this.f}}
A.cZ.prototype={
i(a){return"Unsupported operation: "+this.a}}
A.ew.prototype={
i(a){var s=this.a
return s!=null?"UnimplementedError: "+s:"UnimplementedError"}}
A.ar.prototype={
i(a){return"Bad state: "+this.a}}
A.dP.prototype={
i(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.h6(s)+"."}}
A.el.prototype={
i(a){return"Out of Memory"},
ga8(){return null},
$iF:1}
A.cW.prototype={
i(a){return"Stack Overflow"},
ga8(){return null},
$iF:1}
A.j4.prototype={
i(a){return"Exception: "+this.a}}
A.h8.prototype={
i(a){var s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=""!==h?"FormatException: "+h:"FormatException",f=this.c,e=this.b
if(typeof e=="string"){if(f!=null)s=f<0||f>e.length
else s=!1
if(s)f=null
if(f==null){if(e.length>78)e=B.h.cI(e,0,75)+"..."
return g+"\n"+e}for(r=1,q=0,p=!1,o=0;o<f;++o){n=e.charCodeAt(o)
if(n===10){if(q!==o||!p)++r
q=o+1
p=!1}else if(n===13){++r
q=o+1
p=!0}}g=r>1?g+(" (at line "+r+", character "+(f-q+1)+")\n"):g+(" (at character "+(f+1)+")\n")
m=e.length
for(o=f;o<m;++o){n=e.charCodeAt(o)
if(n===10||n===13){m=o
break}}l=""
if(m-q>78){k="..."
if(f-q<75){j=q+75
i=q}else{if(m-f<75){i=m-75
j=m
k=""}else{i=f-36
j=f+36}l="..."}}else{j=m
i=q
k=""}return g+l+B.h.cI(e,i,j)+k+"\n"+B.h.cF(" ",f-i+l.length)+"^\n"}else return f!=null?g+(" (at offset "+A.r(f)+")"):g}}
A.u.prototype={
ct(a,b){var s=A.B(this).h("u.E")
if(b)s=A.cI(this,s)
else{s=A.cI(this,s)
s.$flags=1
s=s}return s},
gj(a){var s,r=this.gu(this)
for(s=0;r.k();)++s
return s},
S(a,b){return A.lz(this,b,A.B(this).h("u.E"))},
ga5(a){var s=this.gu(this)
if(!s.k())throw A.c(A.e5())
return s.gl()},
C(a,b){var s,r
A.ae(b,"index")
s=this.gu(this)
for(r=b;s.k();){if(r===0)return s.gl();--r}throw A.c(A.e3(b,b-r,this,null,"index"))},
i(a){return A.nj(this,"(",")")}}
A.ai.prototype={
i(a){return"MapEntry("+A.r(this.a)+": "+A.r(this.b)+")"}}
A.y.prototype={
gv(a){return A.k.prototype.gv.call(this,0)},
i(a){return"null"}}
A.k.prototype={$ik:1,
X(a,b){return this===b},
gv(a){return A.cR(this)},
i(a){return"Instance of '"+A.en(this)+"'"},
gA(a){return A.pB(this)},
toString(){return this.i(this)}}
A.eQ.prototype={
i(a){return""},
$iK:1}
A.cX.prototype={
gj(a){return this.a.length},
i(a){var s=this.a
return s.charCodeAt(0)==0?s:s}}
A.dZ.prototype={
q(a,b,c){this.a.set(b,c)},
i(a){return"Expando:null"}}
A.hy.prototype={
i(a){return"Promise was rejected with a value of `"+(this.a?"undefined":"null")+"`."}}
A.hd.prototype={
$2(a,b){this.a.aj(new A.hb(a),new A.hc(b),t.X)},
$S:42}
A.hb.prototype={
$1(a){var s=this.a
return s.call(s)},
$S:49}
A.hc.prototype={
$2(a,b){var s=A.oF(a,b),r=this.a
r.call(r,s)
return s},
$S:50}
A.kh.prototype={
$1(a){return this.a.B(a)},
$S:9}
A.ki.prototype={
$1(a){if(a==null)return this.a.G(new A.hy(a===undefined))
return this.a.G(a)},
$S:9}
A.ju.prototype={
bC(a){if(a<=0||a>4294967296)throw A.c(A.lw(u.g+a))
return Math.random()*a>>>0}}
A.jv.prototype={
e7(){var s=self.crypto
if(s!=null)if(s.getRandomValues!=null)return
throw A.c(A.bX("No source of cryptographically secure random numbers available."))},
bC(a){var s,r,q,p,o,n,m,l
if(a<=0||a>4294967296)throw A.c(A.lw(u.g+a))
if(a>255)if(a>65535)s=a>16777215?4:3
else s=2
else s=1
r=this.a
r.$flags&2&&A.E(r,11)
r.setUint32(0,0,!1)
q=4-s
p=A.an(Math.pow(256,s))
for(o=a-1,n=(a&o)===0;;){crypto.getRandomValues(J.co(B.aa.ga4(r),q,s))
m=r.getUint32(0,!1)
if(n)return(m&o)>>>0
l=m%a
if(m-l+a<p)return l}}}
A.cV.prototype={
Y(){return"SqliteUpdateKind."+this.b}}
A.al.prototype={
gv(a){return A.ky(this.a,this.b,this.c,B.f)},
X(a,b){if(b==null)return!1
return b instanceof A.al&&b.a===this.a&&b.b===this.b&&b.c===this.c},
i(a){return"SqliteUpdate: "+this.a.i(0)+" on "+this.b+", rowid = "+this.c}}
A.aS.prototype={}
A.ev.prototype={
i(a){var s=this.a
return"SqliteTraceStatement: "+(s==null?"<no sql>":s)+" ("+this.b+")"}}
A.bU.prototype={
i(a){return"SqliteTraceProfile: "+this.a.i(0)+" ("+this.b+")"}}
A.eu.prototype={
i(a){return"SqliteTraceRow ("+this.a+")"}}
A.bT.prototype={
i(a){var s,r,q=this,p=q.e
p=p==null?"":"while "+p+", "
p="SqliteException("+q.c+"): "+p+q.a
s=q.b
if(s!=null)p=p+", "+s
s=q.f
if(s!=null){r=q.d
r=r!=null?" (at position "+A.r(r)+"): ":": "
s=p+"\n  Causing statement"+r+s
p=q.r
p=p!=null?s+(", parameters: "+J.mN(p,new A.hP(),t.N).hc(0,", ")):s}return p.charCodeAt(0)==0?p:p}}
A.hP.prototype={
$1(a){if(t.p.b(a))return"blob ("+a.length+" bytes)"
else return J.aK(a)},
$S:52}
A.fN.prototype={
dc(){var s=this,r=s.d
return r==null?s.d=new A.aZ(s,A.t([],t.fS),new A.fX(s),new A.fY(s),t.fs):r},
eS(){var s=this,r=s.e
return r==null?s.e=new A.aZ(s,A.t([],t.e),new A.fU(s),new A.fV(s),t.bq):r},
bS(){var s=this,r=s.f
return r==null?s.f=new A.aZ(s,A.t([],t.e),new A.fP(s),new A.fQ(s),t.fK):r},
m(){var s,r=this
if(r.w)return
r.w=!0
s=r.d
if(s!=null)s.m()
s=r.f
if(s!=null)s.m()
s=r.e
if(s!=null)s.m()
r.b.cG()},
fM(a,b){var s,r,q
if(this.w)A.w(A.x("This database has already been closed"))
s=this.b
r=s.a
q=r.b_(B.e.af(a),1)
r=r.d
s=A.m7(r,"sqlite3_exec",[s.b,q,0,0,0])
r.dart_sqlite3_free(q)
if(s!==0)A.kW(this,s,"executing",a,b)},
gb0(){if(this.w)A.w(A.x("This database has already been closed"))
var s=this.b
return s.a.d.sqlite3_get_autocommit(s.b)!==0},
eM(a,b,c,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d={}
if(e.w)A.w(A.x("This database has already been closed"))
s=B.e.af(a)
r=e.b
q=r.a
p=q.cc(s)
o=q.bz(4)
n=q.bz(4)
m=new A.im(r,p,o,n)
l=A.t([],t.bb)
d.a=0
k=new A.fR(m,l)
j=new A.fS(d,s)
for(r=s.length,q=q.b;o=d.a,o<r;){i=m.cH(o,r-o,0)
o=i.b
if(o!==0){k.$0()
A.kW(e,o,"preparing statement",a,null)}o=q.buffer
h=B.a.P(o.byteLength,4)
g=new Int32Array(o,0,h)[B.a.D(n,2)]-p
f=i.a
if(f!=null)l.push(new A.bV(f,e,new A.cf(!1).bd(s,d.a,g,!0)))
d.a=g
j.$0()
if(l.length===c)break}if(b)while(o=d.a,o<r){i=m.cH(o,r-o,0)
o=q.buffer
h=B.a.P(o.byteLength,4)
d.a=new Int32Array(o,0,h)[B.a.D(n,2)]-p
f=i.a
if(f!=null){l.push(new A.bV(f,e,""))
k.$0()
throw A.c(A.b4(a,"sql","Had an unexpected trailing statement."))}else if(i.b!==0){k.$0()
throw A.c(A.b4(a,"sql","Has trailing data after the first sql statement:"))}j.$0()}m.m()
return l},
dE(a,b){var s=this.eM(a,b,1,!1,!0)
if(s.length===0)throw A.c(A.b4(a,"sql","Must contain an SQL statement."))
return B.b.ga5(s)},
hr(a){return this.dE(a,!1)}}
A.fX.prototype={
$0(){var s=this.a,r=s.b
r.a.dn(r.b,new A.fW(s))},
$S:0}
A.fW.prototype={
$3(a,b,c){var s=A.nI(a)
if(s==null)return
this.a.d.ce(new A.al(s,b,c))},
$S:54}
A.fY.prototype={
$0(){var s=this.a.b
s.a.dn(s.b,null)
return null},
$S:0}
A.fU.prototype={
$0(){var s=this.a,r=s.b
r.a.dm(r.b,new A.fT(s))
return null},
$S:0}
A.fT.prototype={
$0(){this.a.e.ce(null)},
$S:0}
A.fV.prototype={
$0(){var s=this.a.b
s.a.dm(s.b,null)
return null},
$S:0}
A.fP.prototype={
$0(){var s=this.a,r=s.b
r.a.dl(r.b,new A.fO(s))
return null},
$S:0}
A.fO.prototype={
$0(){var s=this.a.f
s.ce(null)
return 0},
$S:3}
A.fQ.prototype={
$0(){var s=this.a.b
s.a.dl(s.b,null)
return null},
$S:0}
A.fR.prototype={
$0(){var s,r,q,p,o,n
this.a.m()
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.Q)(s),++q){p=s[q]
if(!p.r){p.r=!0
if(!p.f){o=p.a
o.c.d.sqlite3_reset(o.b)
p.f=!0}o=p.a
n=o.c
n.d.sqlite3_finalize(o.b)
n=n.w
if(n!=null){n=n.a
if(n!=null)n.unregister(o.d)}}}},
$S:0}
A.fS.prototype={
$0(){var s,r=this.a,q=this.b,p=q.length
for(;;){s=r.a
if(!(s<p&&q[s]===0))break
r.a=s+1}},
$S:0}
A.aZ.prototype={
gaN(){var s=this.r
return s==null?this.r=this.cY(!1):s},
cY(a){return new A.aH(new A.jJ(this,a),this.$ti.h("aH<1>"))},
ce(a){var s,r,q,p,o,n,m
for(s=this.c,r=s.length,q=0;q<s.length;s.length===r||(0,A.Q)(s),++q){p=s[q]
o=p.a
if(p.b){n=o.b
if(n>=4)A.w(o.a9())
if((n&1)!==0)o.gO().aq(a)}else{n=o.b
if(n>=4)A.w(o.a9())
if((n&1)!==0)o.aa(a)
else if((n&3)===0){o=o.aS()
n=new A.aY(a)
m=o.c
if(m==null)o.b=o.c=n
else{m.sai(n)
o.c=n}}}}},
m(){var s,r,q,p=this
for(s=p.c,r=s.length,q=0;q<s.length;s.length===r||(0,A.Q)(s),++q)s[q].a.m()
p.d=null
if(p.b){p.f.$0()
p.b=!1}}}
A.jJ.prototype={
$1(a){var s,r,q=this.a
if(q.a.w){a.m()
return}s=this.b
r=new A.jK(q,a,s)
a.r=a.e=new A.jL(q,a,s)
a.f=r
r.$0()},
$S(){return this.a.$ti.h("~(bf<1>)")}}
A.jK.prototype={
$0(){var s=this.a,r=s.c,q=r.length
r.push(new A.dm(this.b,this.c))
if(q===0){if(s.a.w)A.w(A.x("This database has already been closed"))
s.e.$0()
s.b=!0}},
$S:0}
A.jL.prototype={
$0(){var s=this.a,r=s.c
B.b.t(r,new A.dm(this.b,this.c))
r=r.length
if(r===0&&!s.a.w){s.f.$0()
s.b=!1}},
$S:0}
A.hO.prototype={
dA(){var s=null,r=this.a.a.d.sqlite3_initialize()
if(r!==0)throw A.c(A.lA(s,s,r,"Error returned by sqlite3_initialize",s,s,s))},
hn(a,b){var s,r,q,p,o,n,m,l,k,j,i
this.dA()
switch(2){case 2:break}s=this.a
r=s.a
q=r.b_(B.e.af(a),1)
p=r.bz(4)
o=r.b_(B.e.af(b),1)
n=r.d
m=n.sqlite3_open_v2(q,p,6,o)
l=A.aj(r.b.buffer,0,null)[B.a.D(p,2)]
n.dart_sqlite3_free(q)
n.dart_sqlite3_free(p)
n.dart_sqlite3_free(o)
k=new A.k()
j=new A.ie(r,l,k)
r=r.r
if(r!=null)r.df(j,l,k)
if(m!==0){i=A.m9(s,j,m,"opening the database",null,null)
j.cG()
throw A.c(i)}n.sqlite3_extended_result_codes(l,1)
return new A.fN(s,j,!1)}}
A.bV.prototype={
a1(a,b){A.kW(this.b,a,b,this.d,this.e)},
be(){if(this.r||this.b.w)throw A.c(A.x(u.n))},
cX(){var s,r=this,q=r.f=!1,p=r.a,o=p.b
p=p.c.d
do s=p.sqlite3_step(o)
while(s===100)
r.b7()
if(s!==0?s!==101:q)r.a1(s,"executing statement")},
ec(a){var s
this.be()
s=this.a
s=s.c.d.sqlite3_bind_parameter_count(s.b)
if(0!==s)A.w(A.b4(a,"parameters","Expected "+A.r(s)+" parameters, got 0"))
return},
cO(a){A:{if(a instanceof A.hl){this.ec(a.a)
break A}if(a instanceof A.cv)a.a.$1(this)}},
b7(){if(!this.f){var s=this.a
s.c.d.sqlite3_reset(s.b)
this.f=!0}},
m(){var s,r,q=this
if(!q.r){q.r=!0
q.b7()
s=q.a
r=s.c
r.d.sqlite3_finalize(s.b)
r=r.w
if(r!=null)r.dr(s.d)}},
fO(a){var s=this
s.be()
s.b7()
s.cO(a)
s.cX()}}
A.e2.prototype={
bI(a,b){return this.d.ae(a)?1:0},
cz(a,b){this.d.t(0,a)},
cA(a){return new v.G.URL(a,"file:///").pathname},
am(a,b){var s,r=a.a
if(r==null)r=A.lf(this.b,"/")
s=this.d
if(!s.ae(r))if((b&4)!==0)s.q(0,r,new A.as(new Uint8Array(0),0))
else throw A.c(A.aG(14))
return new A.cd(new A.eG(this,r,(b&8)!==0),0)},
cC(a){}}
A.eG.prototype={
dG(a,b){var s,r=this.a.d.n(0,this.b)
if(r==null||r.b<=b)return 0
s=Math.min(a.length,r.b-b)
B.d.R(a,0,s,J.co(B.d.ga4(r.a),b,s))
return s},
cw(){return this.d>=2?1:0},
bJ(){if(this.c)this.a.d.t(0,this.b)},
aJ(){return this.a.d.n(0,this.b).b},
cB(a){this.d=a},
cD(a){},
b9(a){var s=this.a.d,r=this.b,q=s.n(0,r)
if(q==null){s.q(0,r,new A.as(new Uint8Array(0),0))
s.n(0,r).sj(0,a)}else q.sj(0,a)},
cE(a){this.d=a},
aK(a,b){var s,r=this.a.d,q=this.b,p=r.n(0,q)
if(p==null){p=new A.as(new Uint8Array(0),0)
r.q(0,q,p)}s=b+a.length
if(s>p.b)p.sj(0,s)
p.R(0,b,s,a)}}
A.kg.prototype={
$1(a){return a.length!==0},
$S:72}
A.dL.prototype={}
A.hA.prototype={
Y(){return"OpenMode."+this.b}}
A.b8.prototype={}
A.hl.prototype={}
A.cv.prototype={}
A.aV.prototype={
i(a){return"VfsException("+this.a+")"}}
A.cU.prototype={}
A.R.prototype={}
A.dK.prototype={}
A.dJ.prototype={
gbK(){return 0},
dK(a,b){return 12},
gbM(){return 4096},
bL(a,b){var s=this.dG(a,b),r=a.length
if(s<r){B.d.du(a,s,r,0)
throw A.c(B.as)}},
$ia0:1,
$id_:1}
A.bo.prototype={}
A.kl.prototype={
$0(){var s,r,q
for(s=this.a;!s.gaH(0);){if(s.b===0)A.w(A.x("No such element"))
r=s.c
q=r.a
q.toString
q.c8(A.B(r).h("V.E").a(r))
r.d.$0()}},
$S:0}
A.kj.prototype={
$1(a){var s=this.a,r=s.b
s.bf(s.c,new A.bo(a),!1)
if(r===0)v.G.Promise.resolve().then(this.b)},
$S:7}
A.kk.prototype={
$4(a,b,c,d){this.a.$1(c.cd(d))},
$S:77}
A.ik.prototype={}
A.ie.prototype={
cG(){var s=this.a,r=s.r
if(r!=null)r.dr(this.c)
s.d.sqlite3_close_v2(this.b)}}
A.im.prototype={
m(){var s=this,r=s.a.a.d
r.dart_sqlite3_free(s.b)
r.dart_sqlite3_free(s.c)
r.dart_sqlite3_free(s.d)},
cH(a,b,c){var s,r,q=this,p=q.a,o=p.a,n=q.c
p=A.m7(o.d,"sqlite3_prepare_v3",[p.b,q.b+a,b,c,n,q.d])
s=A.aj(o.b.buffer,0,null)[B.a.D(n,2)]
if(s===0)r=null
else{n=new A.k()
r=new A.il(s,o,n)
o=o.w
if(o!=null)o.df(r,s,n)}return new A.eN(r,p)}}
A.il.prototype={
dY(a,b,c,d){var s,r
if(d===0)return
s=this.c
r=s.d.sqlite3_column_blob(this.b,a)
B.d.R(b,c,c+d,A.ad(s.b.buffer,r,d))}}
A.bl.prototype={}
A.bm.prototype={}
A.bZ.prototype={
n(a,b){A.aj(this.a.b.buffer,0,null)
B.a.D(this.c+b*4,2)
return new A.bm()},
q(a,b,c){throw A.c(A.bX("Setting element in WasmValueList"))},
gj(a){return this.b}}
A.dS.prototype={
hj(a){var s,r,q=this.b
q===$&&A.J()
s="[sqlite3] "+A.c_(q,a,null)
r=$.p6
if(r==null)A.pN(s)
else r.$1(s)},
hh(a,b){var s,r,q,p=A.bJ(a)*1000
if(p<-864e13||p>864e13)A.w(A.a9(p,-864e13,864e13,"millisecondsSinceEpoch",null))
s=new A.dV(p,0,!1)
r=this.b
r===$&&A.J()
q=A.ny(r.buffer,b,8)
q.$flags&2&&A.E(q)
q[0]=A.lt(s)
q[1]=A.lr(s)
q[2]=A.lq(s)
q[3]=A.lp(s)
q[4]=A.ls(s)-1
q[5]=A.lu(s)-1900
q[6]=B.a.bN(A.nC(s),7)},
hY(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j=null
try{p=this.b
p===$&&A.J()
s=new A.cU(A.iu(p,b,j))
r=a.am(s,d)
if(e!==0){o=r.b
n=A.aj(p.buffer,0,j)
m=B.a.D(e,2)
n.$flags&2&&A.E(n)
n[m]=o}p=A.aj(p.buffer,0,j)
o=B.a.D(c,2)
p.$flags&2&&A.E(p)
p[o]=0
l=r.a
return l}catch(k){p=A.Z(k)
if(p instanceof A.aV){q=p
p=this.b
p===$&&A.J()
o=q.a
p=A.aj(p.buffer,0,j)
n=B.a.D(c,2)
p.$flags&2&&A.E(p)
p[n]=o}else{p=this.b
p===$&&A.J()
p=p.buffer
p=A.aj(p,0,j)
o=B.a.D(c,2)
p.$flags&2&&A.E(p)
p[o]=1}}return j},
hL(a,b,c){return A.a2(new A.fx(this,b,a,c))},
hD(a,b,c,d){return A.a2(new A.ft(this,b,a,c,d))},
hU(a,b,c,d){return A.a2(new A.fC(this,b,a,c,d))},
i_(a,b,c){return A.a2(new A.fE(this,c,b,a))},
i4(a,b){return A.a2(new A.fH(a,b))},
hJ(a,b){return A.a2(new A.fw(this,a,b))},
hH(a){return A.a2(new A.fv(a))},
i1(a,b,c,d){return A.a2(new A.fF(this,a,b,c,d))},
ic(a,b,c,d){return A.a2(new A.fL(this,a,b,c,d))},
i8(a,b){return A.a2(new A.fJ(a,b))},
i6(a,b){return A.a2(new A.fI(a,b))},
hQ(a,b){return A.a2(new A.fB(this,a,b))},
hS(a,b){return A.a2(new A.fA(this,a,b))},
hW(a,b){return A.a2(new A.fD(a,b))},
ia(a,b){return A.a2(new A.fK(a,b))},
hF(a,b){return A.a2(new A.fu(this,a,b))},
hM(a){return A.aI(new A.fy(a),0)},
hO(a,b,c){return A.aI(new A.fz(a,b,c),10)},
i2(a){return A.aI(new A.fG(a),4096)},
fw(a){A.aI(a,null)},
fo(a){return A.aI(a,1)},
fu(a,b,c,d,e){A.aI(new A.fr(this,d,a,b,e),null)},
fs(a,b,c,d){var s,r,q
switch(b){case 1:r=this.b
r===$&&A.J()
r=new A.ev(A.iu(r,d,null),c)
break
case 2:r=new A.fq(this,d,c).$0()
break
case 4:r=new A.eu(c)
break
default:r=null
break}s=r
if(s==null)return 0
try{r=a.$1(s)
return r}catch(q){return 0}},
fE(a,b,c,d){var s=a.gil(),r=this.a
r===$&&A.J()
s.$2(new A.bl(),new A.bZ(r,c,d))},
fI(a,b,c,d){var s=a.gio(),r=this.a
r===$&&A.J()
s.$2(new A.bl(),new A.bZ(r,c,d))},
fG(a,b,c,d){var s=a.gim(),r=this.a
r===$&&A.J()
s.$2(new A.bl(),new A.bZ(r,c,d))},
fK(a,b){var s=a.gip()
this.a===$&&A.J()
s.$1(new A.bl())},
fC(a,b){var s=a.gik()
this.a===$&&A.J()
s.$1(new A.bl())},
fA(a,b,c,d,e){return A.aI(new A.fs(this,c,b,e,d,a),0)},
fm(a,b){return A.aI(new A.fp(a,b),0)},
fk(a,b){return A.aI(new A.fo(a,b),1)},
fi(a,b,c){return A.aI(new A.fn(a,b,c),2)}}
A.fx.prototype={
$0(){var s=this,r=s.a.b
r===$&&A.J()
s.c.cz(A.c_(r,s.b,null),s.d)},
$S:0}
A.ft.prototype={
$0(){var s,r,q=this,p=q.a.b
p===$&&A.J()
s=q.c.bI(A.c_(p,q.b,null),q.d)
p=A.aj(p.buffer,0,null)
r=B.a.D(q.e,2)
p.$flags&2&&A.E(p)
p[r]=s},
$S:0}
A.fC.prototype={
$0(){var s,r,q,p=this,o=p.a.b
o===$&&A.J()
s=B.e.af(p.c.cA(A.c_(o,p.b,null)))
r=s.length
if(r>=p.d)throw A.c(A.aG(14))
o=A.ad(o.buffer,0,null)
q=p.e
B.d.aL(o,q,s)
o.$flags&2&&A.E(o)
o[q+r]=0},
$S:0}
A.fE.prototype={
$0(){var s,r=this,q=r.a.b
q===$&&A.J()
s=A.ad(q.buffer,r.b,r.c)
q=r.d
if(q!=null)A.l_(s,q.b)
else return A.l_(s,null)},
$S:0}
A.fH.prototype={
$0(){this.a.cC(A.l9(this.b))},
$S:0}
A.fw.prototype={
$0(){var s=Date.now(),r=this.a.b
r===$&&A.J()
s=A.ho(s)
A.ln(A.lm(r.buffer,0,null),this.c,s,!0)},
$S:0}
A.fv.prototype={
$0(){return this.a.bJ()},
$S:0}
A.fF.prototype={
$0(){var s=this,r=s.a.b
r===$&&A.J()
s.b.bL(A.ad(r.buffer,s.c,s.d),A.bJ(s.e))},
$S:0}
A.fL.prototype={
$0(){var s=this,r=s.a.b
r===$&&A.J()
s.b.aK(A.ad(r.buffer,s.c,s.d),A.bJ(s.e))},
$S:0}
A.fJ.prototype={
$0(){return this.a.b9(A.bJ(this.b))},
$S:0}
A.fI.prototype={
$0(){return this.a.cD(this.b)},
$S:0}
A.fB.prototype={
$0(){var s,r,q=this.b.aJ()
if(q>2147483647)throw A.c(A.aG(1802))
s=this.a.b
s===$&&A.J()
s=A.aj(s.buffer,0,null)
r=B.a.D(this.c,2)
s.$flags&2&&A.E(s)
s[r]=q},
$S:0}
A.fA.prototype={
$0(){var s,r=this.b.aJ(),q=this.a.b
q===$&&A.J()
s=A.ho(r)
A.ln(A.lm(q.buffer,0,null),this.c,s,!0)},
$S:0}
A.fD.prototype={
$0(){return this.a.cB(this.b)},
$S:0}
A.fK.prototype={
$0(){return this.a.cE(this.b)},
$S:0}
A.fu.prototype={
$0(){var s,r=this.b.cw(),q=this.a.b
q===$&&A.J()
q=A.aj(q.buffer,0,null)
s=B.a.D(this.c,2)
q.$flags&2&&A.E(q)
q[s]=r},
$S:0}
A.fy.prototype={
$0(){return this.a.gbK()},
$S:3}
A.fz.prototype={
$0(){var s=this.a
if(t.b.b(s))return s.dK(this.b,this.c)
return 12},
$S:3}
A.fG.prototype={
$0(){var s=this.a
if(t.b.b(s))return s.gbM()
return 4096},
$S:3}
A.fr.prototype={
$0(){var s=this,r=s.a.b
r===$&&A.J()
s.c.$3(s.d,A.c_(r,s.b,null),A.bJ(s.e))},
$S:2}
A.fq.prototype={
$0(){var s,r=this.a.b
r===$&&A.J()
s=this.b
return new A.bU(A.l9(B.a.P((A.aj(r.buffer,0,null)[B.a.D(s,2)]>>>0)+(A.aj(r.buffer,0,null)[B.a.D(s+4,2)]>>>0)*4294967296,1000)),this.c)},
$S:48}
A.fs.prototype={
$0(){var s,r,q=this,p=q.a.b
p===$&&A.J()
s=A.iu(p,q.b,q.c)
r=A.iu(p,q.d,q.e)
return q.f.gig().$2(s,r)},
$S:3}
A.fp.prototype={
$0(){return this.a.$1(this.b)},
$S:3}
A.fo.prototype={
$0(){return this.a.gii().$1(this.b)},
$S:3}
A.fn.prototype={
$0(){return this.a.gih().$2(this.b,this.c)},
$S:3}
A.cr.prototype={
I(a,b,c,d){var s,r=null,q={},p=A.W(A.ku(this.a,v.G.Symbol.asyncIterator,r,r,r,r)),o=this.$ti.h("ce<1>"),n=new A.ce(r,r,r,r,o)
q.a=null
s=new A.f_(q,this,p,n)
n.d=s
n.f=new A.f0(q,n,s)
return new A.c6(n,o.h("c6<1>")).I(a,b,c,d)},
b5(a,b,c){return this.I(a,null,b,c)}}
A.f_.prototype={
$0(){var s,r=this,q=r.c.next(),p=r.a
p.a=q
s=r.d
A.Y(q,t.m).aj(new A.f1(p,r.b,s,r),s.gf4(),t.P)},
$S:0}
A.f1.prototype={
$1(a){var s,r,q=this,p=a.done
if(p==null)p=null
s=a.value
r=q.c
if(p===!0){r.m()
q.a.a=null}else{r.F(0,s==null?q.b.$ti.c.a(s):s)
q.a.a=null
p=r.b
if(!((p&1)!==0?(r.gO().e&4)!==0:(p&2)===0))q.d.$0()}},
$S:8}
A.f0.prototype={
$0(){var s,r
if(this.a.a==null){s=this.b
r=s.b
s=!((r&1)!==0?(s.gO().e&4)!==0:(r&2)===0)}else s=!1
if(s)this.c.$0()},
$S:0}
A.bp.prototype={
p(){var s=0,r=A.h(t.H),q=this,p
var $async$p=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:p=q.b
if(p!=null)p.p()
p=q.c
if(p!=null)p.p()
q.c=q.b=null
return A.e(null,r)}})
return A.f($async$p,r)},
gl(){var s=this.a
return s==null?A.w(A.x("Await moveNext() first")):s},
k(){var s,r,q,p=this,o=p.a
if(o!=null)o.continue()
o=new A.j($.m,t.k)
s=new A.D(o,t.fa)
r=p.d
q=t.m
p.b=A.a1(r,"success",new A.iY(p,s),!1,q)
p.c=A.a1(r,"error",new A.iZ(p,s),!1,q)
return o}}
A.iY.prototype={
$1(a){var s,r=this.a
r.p()
s=r.$ti.h("1?").a(r.d.result)
r.a=s
this.b.B(s!=null)},
$S:1}
A.iZ.prototype={
$1(a){var s=this.a
s.p()
s=s.d.error
if(s==null)s=a
this.b.G(s)},
$S:1}
A.fe.prototype={
$1(a){this.a.B(this.c.a(this.b.result))},
$S:1}
A.ff.prototype={
$1(a){var s=this.b.error
if(s==null)s=a
this.a.G(s)},
$S:1}
A.fj.prototype={
$1(a){this.a.B(this.c.a(this.b.result))},
$S:1}
A.fk.prototype={
$1(a){var s=this.b.error
if(s==null)s=a
this.a.G(s)},
$S:1}
A.fl.prototype={
$1(a){this.a.G(new A.ar("IndexedDB open blocked"))},
$S:1}
A.h7.prototype={
$1(a){return A.W(a[1])},
$S:51}
A.ig.prototype={
fd(){var s={}
s.dart=new A.ih(this).$0()
return s},
by(a){return this.hd(a)},
hd(a){var s=0,r=A.h(t.m),q,p=this,o,n
var $async$by=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:s=3
return A.b(A.Y(v.G.WebAssembly.instantiateStreaming(a,p.fd()),t.m),$async$by)
case 3:o=c
n=o.instance.exports
if("_initialize" in n)t.g.a(n._initialize).call()
q=o.instance
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$by,r)}}
A.ih.prototype={
$0(){var s=this.a.a,r=A.W(v.G.Object),q=A.W(r.create.apply(r,[null]))
q.error_log=A.aw(s.ghi())
q.localtime=A.a4(s.ghg())
q.xOpen=A.kJ(s.ghX())
q.xDelete=A.k_(s.ghK())
q.xAccess=A.by(s.ghC())
q.xFullPathname=A.by(s.ghT())
q.xRandomness=A.k_(s.ghZ())
q.xSleep=A.a4(s.gi3())
q.xCurrentTimeInt64=A.a4(s.ghI())
q.xClose=A.aw(s.ghG())
q.xRead=A.by(s.gi0())
q.xWrite=A.by(s.gib())
q.xTruncate=A.a4(s.gi7())
q.xSync=A.a4(s.gi5())
q.xFileSize=A.a4(s.ghP())
q.xFileSize64=A.a4(s.ghR())
q.xLock=A.a4(s.ghV())
q.xUnlock=A.a4(s.gi9())
q.xCheckReservedLock=A.a4(s.ghE())
q.xDeviceCharacteristics=A.aw(s.gbK())
q.xFileControl=A.k_(s.ghN())
q.xSectorSize=A.aw(s.gbM())
q["dispatch_()v"]=A.aw(s.gfv())
q["dispatch_()i"]=A.aw(s.gfn())
q.dispatch_update=A.kJ(s.gft())
q.dispatch_trace=A.by(s.gfq())
q.dispatch_xFunc=A.by(s.gfD())
q.dispatch_xStep=A.by(s.gfH())
q.dispatch_xInverse=A.by(s.gfF())
q.dispatch_xValue=A.a4(s.gfJ())
q.dispatch_xFinal=A.a4(s.gfB())
q.dispatch_compare=A.kJ(s.gfz())
q.dispatch_busy=A.a4(s.gfl())
q.changeset_apply_filter=A.a4(s.gfj())
q.changeset_apply_conflict=A.k_(s.gfh())
return q},
$S:16}
A.bY.prototype={}
A.f6.prototype={
bD(){var s=0,r=A.h(t.H),q=this,p,o
var $async$bD=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:p=new A.j($.m,t._)
o=v.G.indexedDB.open(q.b,1)
o.onupgradeneeded=A.aw(new A.f9(o))
new A.D(p,t.G).B(A.n1(o,t.m))
s=2
return A.b(p,$async$bD)
case 2:q.a=b
return A.e(null,r)}})
return A.f($async$bD,r)},
aB(a,b){return this.eT(a,b)},
eT(a,b){var s=0,r=A.h(t.H),q=this,p,o,n
var $async$aB=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:n=q.a
n.toString
p=n.transaction($.mH(),b)
o=A.o1(p)
s=2
return A.b(A.pP(new A.f8(a,o,p),t.aQ),$async$aB)
case 2:s=3
return A.b(o.b.a,$async$aB)
case 3:if(o.c){n=q.a
if(n!=null)n.close()
q.a=null}return A.e(null,r)}})
return A.f($async$aB,r)},
eL(a){return this.aB(new A.f7(a),"readwrite")}}
A.f9.prototype={
$1(a){var s=A.W(this.a.result)
if(J.M(a.oldVersion,0)){s.createObjectStore("files",{autoIncrement:!0}).createIndex("fileName","name",{unique:!0})
s.createObjectStore("blocks")}},
$S:8}
A.f8.prototype={
$0(){var s=0,r=A.h(t.P),q=1,p=[],o=this,n,m,l
var $async$$0=A.i(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:q=3
s=6
return A.b(o.a.$1(o.b),$async$$0)
case 6:q=1
s=5
break
case 3:q=2
l=p.pop()
m=o.b
m.d=!0
m.a.abort()
throw l
s=5
break
case 2:s=1
break
case 5:o.c.commit()
return A.e(null,r)
case 1:return A.d(p.at(-1),r)}})
return A.f($async$$0,r)},
$S:53}
A.f7.prototype={
$1(a){return this.dL(a)},
dL(a){var s=0,r=A.h(t.H),q=this,p,o,n
var $async$$1=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:p=q.a,o=p.length,n=0
case 2:if(!(n<p.length)){s=4
break}s=5
return A.b(p[n].H(a),$async$$1)
case 5:case 3:p.length===o||(0,A.Q)(p),++n
s=2
break
case 4:return A.e(null,r)}})
return A.f($async$$1,r)},
$S:11}
A.dc.prototype={
e6(a){var s=this,r=s.a
r.oncomplete=A.eU(new A.jo(s))
r.onabort=A.eU(new A.jp(s))
r.onerror=A.eU(new A.jq(s))},
c4(a,b,c){var s=t.t
return v.G.IDBKeyRange.bound(A.t([a,c],s),A.t([a,b],s))},
eN(a){return this.c4(a,9007199254740992,0)},
eO(a,b){return this.c4(a,9007199254740992,b)},
bx(){var s=0,r=A.h(t.g6),q,p=this,o,n,m,l,k
var $async$bx=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:l=A.aB(t.N,t.S)
k=new A.bp(p.e.index("fileName").openKeyCursor(),t.O)
case 3:s=5
return A.b(k.k(),$async$bx)
case 5:if(!b){s=4
break}o=k.a
if(o==null)o=A.w(A.x("Await moveNext() first"))
n=o.key
n.toString
A.dz(n)
m=o.primaryKey
m.toString
l.q(0,n,A.an(A.bx(m)))
s=3
break
case 4:q=l
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bx,r)},
bn(a){return this.fP(a)},
fP(a){var s=0,r=A.h(t.I),q,p=this,o
var $async$bn=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:o=A
s=3
return A.b(A.aq(p.e.index("fileName").getKey(a),t.i),$async$bn)
case 3:q=o.an(c)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bn,r)},
c5(a){return A.aq(this.e.get(a),t.A).b8(new A.jn(a),t.m)},
aM(a,b){return this.dZ(a,b)},
dZ(a,b){var s=0,r=A.h(t.fQ),q,p=this,o,n,m,l,k,j,i,h,g,f,e
var $async$aM=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:s=3
return A.b(p.c5(a),$async$aM)
case 3:h=d
g=h.length
f=new A.as(new Uint8Array(g),g)
e=new A.bp(p.f.openCursor(p.eN(a)),t.O)
g=t.a,o=v.G,n=t.c,m=t.H
case 4:s=6
return A.b(e.k(),$async$aM)
case 6:if(!d){s=5
break}l=e.a
if(l==null)l=A.w(A.x("Await moveNext() first"))
k=n.a(l.key)
j=A.an(A.bx(k[1]))
if(j>=h.length){s=5
break}i=new A.jr(f,j,Math.min(4096,h.length-j))
if(l.value instanceof o.Blob)b.push(A.hI(A.W(l.value)).b8(i,m))
else i.$1(g.a(l.value))
s=4
break
case 5:q=f
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$aM,r)},
bk(a){return this.fc(a)},
fc(a){var s=0,r=A.h(t.S),q,p=this,o
var $async$bk=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:if((p.b.a.a&30)!==0)A.w(A.x("IDB transaction already completed"))
o=A
s=3
return A.b(A.aq(p.e.put({name:a,length:0}),t.i),$async$bk)
case 3:q=o.an(c)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bk,r)},
al(a,b){return this.hB(a,b)},
hB(a,b){var s=0,r=A.h(t.H),q=this,p,o,n,m,l
var $async$al=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:if((q.b.a.a&30)!==0)A.w(A.x("IDB transaction already completed"))
s=2
return A.b(q.c5(a),$async$al)
case 2:p=d
o=b.b
n=A.B(o).h("aA<1>")
m=A.cI(new A.aA(o,n),n.h("u.E"))
B.b.dU(m)
s=3
return A.b(A.le(new A.aC(m,new A.js(new A.jt(q,a),b),A.av(m).h("aC<1,v<~>>")),t.H),$async$al)
case 3:s=b.c!==p.length?4:5
break
case 4:l=new A.bp(q.e.openCursor(a),t.O)
s=6
return A.b(l.k(),$async$al)
case 6:s=7
return A.b(A.aq(l.gl().update({name:p.name,length:b.c}),t.X),$async$al)
case 7:case 5:return A.e(null,r)}})
return A.f($async$al,r)},
ak(a,b,c){return this.hy(0,b,c)},
hy(a,b,c){var s=0,r=A.h(t.H),q=this,p,o
var $async$ak=A.i(function(d,e){if(d===1)return A.d(e,r)
for(;;)switch(s){case 0:if((q.b.a.a&30)!==0)A.w(A.x("IDB transaction already completed"))
s=2
return A.b(q.c5(b),$async$ak)
case 2:p=e
s=p.length>c?3:4
break
case 3:s=5
return A.b(A.aq(q.f.delete(q.eO(b,B.a.P(c,4096)*4096)),t.X),$async$ak)
case 5:case 4:o=new A.bp(q.e.openCursor(b),t.O)
s=6
return A.b(o.k(),$async$ak)
case 6:s=7
return A.b(A.aq(o.gl().update({name:p.name,length:c}),t.X),$async$ak)
case 7:return A.e(null,r)}})
return A.f($async$ak,r)},
bm(a){return this.fg(a)},
fg(a){var s=0,r=A.h(t.H),q=this,p
var $async$bm=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:if((q.b.a.a&30)!==0)A.w(A.x("IDB transaction already completed"))
p=t.X
s=2
return A.b(A.le(A.t([A.aq(q.f.delete(q.c4(a,9007199254740992,0)),p),A.aq(q.e.delete(a),p)],t.M),t.H),$async$bm)
case 2:return A.e(null,r)}})
return A.f($async$bm,r)}}
A.jo.prototype={
$0(){this.a.b.L()},
$S:2}
A.jp.prototype={
$0(){var s=this.a,r=s.b
if((r.a.a&30)===0)if(s.d)r.L()
else{s=s.a.error
r.G(s==null?new v.G.DOMException("IDB transaction aborted"):s)}},
$S:2}
A.jq.prototype={
$0(){var s=this.a,r=s.b
if((r.a.a&30)===0){s=s.a.error
r.G(s==null?new v.G.DOMException("IDB transaction error"):s)}},
$S:2}
A.jn.prototype={
$1(a){if(a==null)throw A.c(A.b4(this.a,"fileId","File not found in database"))
else return a},
$S:55}
A.jr.prototype={
$1(a){var s=this.a
s.aL(s,this.b,J.co(a,0,this.c))},
$S:56}
A.jt.prototype={
dR(a,b){var s=0,r=A.h(t.H),q=this,p,o,n,m,l,k
var $async$$2=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:p=q.a.f
o=q.b
n=t.t
s=2
return A.b(A.aq(p.openCursor(v.G.IDBKeyRange.only(A.t([o,a],n))),t.A),$async$$2)
case 2:m=d
l=t.a.a(B.d.ga4(b))
k=t.X
s=m==null?3:5
break
case 3:s=6
return A.b(A.aq(p.put(l,A.t([o,a],n)),k),$async$$2)
case 6:s=4
break
case 5:s=7
return A.b(A.aq(m.update(l),k),$async$$2)
case 7:case 4:return A.e(null,r)}})
return A.f($async$$2,r)},
$2(a,b){return this.dR(a,b)},
$S:87}
A.js.prototype={
$1(a){var s=this.b.b.n(0,a)
s.toString
return this.a.$2(a,s)},
$S:58}
A.j5.prototype={
f1(a,b,c){B.d.aL(this.b.dF(a,new A.j6(this,a)),b,c)},
f9(a,b){var s,r,q,p,o,n,m,l
for(s=b.length,r=0;r<s;r=l){q=a+r
p=B.a.P(q,4096)
o=B.a.bN(q,4096)
n=s-r
if(o!==0)m=Math.min(4096-o,n)
else{m=Math.min(4096,n)
o=0}l=r+m
this.f1(p*4096,o,J.co(B.d.ga4(b),b.byteOffset+r,m))}this.c=Math.max(this.c,a+s)}}
A.j6.prototype={
$0(){var s=new Uint8Array(4096),r=this.a.a,q=r.length,p=this.b
if(q>p)B.d.aL(s,0,J.co(B.d.ga4(r),r.byteOffset+p,Math.min(4096,q-p)))
return s},
$S:59}
A.eL.prototype={}
A.aO.prototype={
aZ(a){var s=this
if(s.e||s.d.a==null)A.w(A.aG(10))
if(a.ci(s.x)){s.ab(!0)
return a.d.a}else return A.he(null,t.H)},
ab(a){return this.eZ(a)},
eZ(a){var s=0,r=A.h(t.H),q,p=this,o,n
var $async$ab=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:if(a&&!p.r){s=1
break}s=p.f==null&&!p.x.gaH(0)?3:4
break
case 3:o=p.x
n=A.cI(o,o.$ti.h("u.E"))
o.V(0)
o=p.d.eL(n).J(new A.hj(p,n,a))
p.f=o
s=5
return A.b(o,$async$ab)
case 5:case 4:case 1:return A.e(q,r)}})
return A.f($async$ab,r)},
m(){var s=0,r=A.h(t.H),q,p=this,o,n
var $async$m=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:if(!p.e){o=p.aZ(new A.da(new A.hk(),new A.D(new A.j($.m,t.D),t.F)))
p.e=!0
p.ab(!1)
q=o
s=1
break}else{n=p.x
if(!n.gaH(0)){q=n.gcn(0).d.a
s=1
break}}case 1:return A.e(q,r)}})
return A.f($async$m,r)},
au(a,b){return this.el(a,b)},
el(a,b){var s=0,r=A.h(t.S),q,p=this,o,n
var $async$au=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:n=p.z
s=n.ae(b)?3:5
break
case 3:n=n.n(0,b)
n.toString
q=n
s=1
break
s=4
break
case 5:s=6
return A.b(a.bn(b),$async$au)
case 6:o=d
o.toString
n.q(0,b,o)
q=o
s=1
break
case 4:case 1:return A.e(q,r)}})
return A.f($async$au,r)},
aT(){var s=0,r=A.h(t.H),q=this,p
var $async$aT=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:p=A.t([],t.M)
s=2
return A.b(q.d.aB(new A.hi(q,p),"readonly"),$async$aT)
case 2:s=3
return A.b(A.ne(p,t.H),$async$aT)
case 3:return A.e(null,r)}})
return A.f($async$aT,r)},
dw(){var s=this.f
return s==null?this.ab(!1):s},
bI(a,b){return this.w.d.ae(a)?1:0},
cz(a,b){var s=this
s.w.d.t(0,a)
if(!s.y.t(0,a))s.aZ(new A.d6(s,a,new A.D(new A.j($.m,t.D),t.F)))},
cA(a){return new v.G.URL(a,"file:///").pathname},
am(a,b){var s,r,q,p=this,o=a.a
if(o==null)o=A.lf(p.b,"/")
s=p.w
r=s.d.ae(o)?1:0
q=s.am(new A.cU(o),b)
if(r===0)if((b&8)!==0)p.y.F(0,o)
else p.aZ(new A.c8(p,o,new A.D(new A.j($.m,t.D),t.F)))
return new A.cd(new A.eH(p,q.a,o),0)},
cC(a){}}
A.hj.prototype={
$0(){var s,r,q,p,o=this.a
o.f=null
for(s=this.b,r=s.length,q=0;q<s.length;s.length===r||(0,A.Q)(s),++q){p=s[q].d.a
if((p.a&30)!==0)A.w(A.x("Future already completed"))
p.ar(null)}o.ab(this.c)},
$S:2}
A.hk.prototype={
$1(a){return this.dN(a)},
dN(a){var s=0,r=A.h(t.H)
var $async$$1=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:a.c=!0
return A.e(null,r)}})
return A.f($async$$1,r)},
$S:11}
A.hi.prototype={
$1(a){return this.dM(a)},
dM(a){var s=0,r=A.h(t.H),q=this,p,o,n,m,l,k,j
var $async$$1=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:s=2
return A.b(a.bx(),$async$$1)
case 2:m=c
l=q.a
l.z.a3(0,m)
p=m.gds(),p=p.gu(p),o=q.b,l=l.w.d
case 3:if(!p.k()){s=4
break}n=p.gl()
k=l
j=n.a
s=5
return A.b(a.aM(n.b,o),$async$$1)
case 5:k.q(0,j,c)
s=3
break
case 4:return A.e(null,r)}})
return A.f($async$$1,r)},
$S:11}
A.eH.prototype={
bL(a,b){this.b.bL(a,b)},
gbK(){return 0},
gbM(){return 4096},
cw(){return this.b.d>=2?1:0},
bJ(){},
aJ(){return this.b.aJ()},
cB(a){this.b.d=a
return null},
cD(a){},
dK(a,b){return 12},
b9(a){var s=this,r=s.a
if(r.e||r.d.a==null)A.w(A.aG(10))
s.b.b9(a)
if(!r.y.dk(0,s.c))r.aZ(new A.da(new A.jm(s,a),new A.D(new A.j($.m,t.D),t.F)))},
cE(a){this.b.d=a
return null},
aK(a,b){var s,r,q,p,o,n,m=this,l=m.a
if(l.e||l.d.a==null)A.w(A.aG(10))
s=m.c
if(l.y.dk(0,s)){m.b.aK(a,b)
return}r=l.w.d.n(0,s)
if(r==null)r=new A.as(new Uint8Array(0),0)
q=J.co(B.d.ga4(r.a),0,r.b)
m.b.aK(a,b)
p=new Uint8Array(a.length)
B.d.aL(p,0,a)
o=A.t([],t.f6)
n=$.m
o.push(new A.eL(b,p))
l.aZ(new A.cg(l,s,q,o,new A.D(new A.j(n,t.D),t.F)))},
$ia0:1,
$id_:1}
A.jm.prototype={
$1(a){return this.dQ(a)},
dQ(a){var s=0,r=A.h(t.H),q,p=this,o,n
var $async$$1=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:o=p.a
n=a
s=3
return A.b(o.a.au(a,o.c),$async$$1)
case 3:q=n.ak(0,c,p.b)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$1,r)},
$S:11}
A.S.prototype={
ci(a){a.bf(a.c,this,!1)
return!0}}
A.da.prototype={
H(a){return this.w.$1(a)}}
A.d6.prototype={
ci(a){var s,r,q,p
if(!a.gaH(0)){s=a.gcn(0)
for(r=this.x;s!=null;)if(s instanceof A.d6)if(s.x===r)return!1
else s=s.gb6()
else if(s instanceof A.cg){q=s.gb6()
if(s.x===r){p=s.a
p.toString
p.c8(A.B(s).h("V.E").a(s))}s=q}else if(s instanceof A.c8){if(s.x===r){r=s.a
r.toString
r.c8(A.B(s).h("V.E").a(s))
return!1}s=s.gb6()}else break}a.bf(a.c,this,!1)
return!0},
H(a){return this.hu(a)},
hu(a){var s=0,r=A.h(t.H),q=this,p,o,n
var $async$H=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:p=q.w
o=q.x
s=2
return A.b(p.au(a,o),$async$H)
case 2:n=c
p.z.t(0,o)
s=3
return A.b(a.bm(n),$async$H)
case 3:return A.e(null,r)}})
return A.f($async$H,r)}}
A.c8.prototype={
H(a){return this.ht(a)},
ht(a){var s=0,r=A.h(t.H),q=this,p,o,n
var $async$H=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:p=q.x
o=q.w.z
n=p
s=2
return A.b(a.bk(p),$async$H)
case 2:o.q(0,n,c)
return A.e(null,r)}})
return A.f($async$H,r)}}
A.cg.prototype={
ci(a){var s,r=a.b===0?null:a.gcn(0)
for(s=this.x;r!=null;)if(r instanceof A.cg)if(r.x===s){B.b.a3(r.z,this.z)
return!1}else r=r.gb6()
else if(r instanceof A.c8){if(r.x===s)break
r=r.gb6()}else break
a.bf(a.c,this,!1)
return!0},
H(a){return this.hv(a)},
hv(a){var s=0,r=A.h(t.H),q=this,p,o,n,m,l,k
var $async$H=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:m=q.y
l=new A.j5(m,A.aB(t.S,t.p),m.length)
for(m=q.z,p=m.length,o=0;o<m.length;m.length===p||(0,A.Q)(m),++o){n=m[o]
l.f9(n.a,n.b)}k=a
s=3
return A.b(q.w.au(a,q.x),$async$H)
case 3:s=2
return A.b(k.al(c,l),$async$H)
case 2:return A.e(null,r)}})
return A.f($async$H,r)}}
A.bI.prototype={
Y(){return"FileType."+this.b}}
A.bS.prototype={
U(){var s=this.d
if(s!=null)return s
throw A.c(A.x("VFS closed"))},
bI(a,b){var s=$.kn().n(0,a)
if(s==null)return this.e.d.ae(a)?1:0
else return this.U().dt(s)?1:0},
cz(a,b){var s=$.kn().n(0,a)
if(s==null){this.e.d.t(0,a)
return null}else this.U().dC(s,!1,b!==0)},
cA(a){return new v.G.URL(a,"file:///").pathname},
am(a,b){var s,r,q=this,p=a.a
if(p==null)return q.e.am(a,b)
s=$.kn().n(0,p)
if(s==null)return q.e.am(a,b)
r=q.U()
if(!r.dt(s))if((b&4)!==0){r.ag(s).truncate(0)
r.bA(s,!0)}else throw A.c(B.ar)
return new A.cd(new A.eP(q,s,(b&8)!==0),0)},
cC(a){},
m(){var s=this.d
if(s!=null){s.b.close()
s.c.close()
s.d.close()}this.d=null},
a6(a,b){return this.ho(a,b)},
hm(a){return this.a6(a,!1)},
ho(a,b){var s=0,r=A.h(t.H),q=this,p,o,n,m,l,k
var $async$a6=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:m=new A.hN(a,b)
s=2
return A.b(m.$1("meta"),$async$a6)
case 2:l=d
k=J.M(l.getSize(),0)
l.truncate(2)
s=3
return A.b(m.$1("database"),$async$a6)
case 3:p=d
s=4
return A.b(m.$1("journal"),$async$a6)
case 4:o=d
n=q.d=new A.jz(new Uint8Array(2),l,p,o)
if(k){n.bA(B.A,p.getSize()>0)
n.bA(B.B,o.getSize()>0)}return A.e(null,r)}})
return A.f($async$a6,r)}}
A.hN.prototype={
dP(a){var s=0,r=A.h(t.m),q,p=this,o,n
var $async$$1=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:o=t.m
s=3
return A.b(A.Y(p.a.getFileHandle(a,{create:!0}),o),$async$$1)
case 3:n=c
s=4
return A.b(A.Y(p.b?n.createSyncAccessHandle({mode:"readwrite-unsafe"}):n.createSyncAccessHandle(),o),$async$$1)
case 4:q=c
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$1,r)},
$1(a){return this.dP(a)},
$S:60}
A.eP.prototype={
dG(a,b){return A.lc(this.a.U().ag(this.b),a,{at:b})},
cw(){return this.d>=2?1:0},
bJ(){var s=this.a,r=this.b
s.U().ag(r).flush()
if(this.c)s.U().bA(r,!1)},
aJ(){return this.a.U().ag(this.b).getSize()},
cB(a){this.d=a},
cD(a){this.a.U().ag(this.b).flush()},
b9(a){this.a.U().ag(this.b).truncate(a)},
cE(a){this.d=a},
aK(a,b){if(A.ld(this.a.U().ag(this.b),a,{at:b})<a.length)throw A.c(B.at)}}
A.jz.prototype={
dt(a){var s=this.a
if(A.lc(this.b,s,{at:0})!==s.length)A.w(A.aG(10))
return s[a.a]!==0},
dC(a,b,c){var s=this.a,r=b?1:0
s.$flags&2&&A.E(s)
s[a.a]=r
r=this.b
if(A.ld(r,s,{at:0})!==s.length)A.w(A.aG(10))
if(c)r.flush()},
bA(a,b){return this.dC(a,b,!1)},
ag(a){var s
switch(a.a){case 0:s=this.c
break
case 1:s=this.d
break
default:s=null}return s}}
A.i9.prototype={
e4(a,b){var s=this,r=s.c
r.a!==$&&A.mj()
r.a=s
A.j7(new A.ia(s),t.fM)
r=t.S
A.j7(new A.ib(s),r)
s.r=A.j7(new A.ic(s),r)
s.w=A.j7(new A.id(s),r)},
b_(a,b){var s=a.length,r=this.bz(s+b),q=A.ad(this.b.buffer,0,null)
s=r+s
B.d.R(q,r,s,a)
B.d.du(q,s,s+b,0)
return r},
cc(a){return this.b_(a,0)},
bz(a){var s=this.d.dart_sqlite3_malloc(a)
if(s===0)throw A.c(A.x("out of wasm memory"))
return s},
dn(a,b){var s=b==null?null:b
return this.d.dart_sqlite3_updates(a,s)},
dl(a,b){var s=b==null?null:b
return this.d.dart_sqlite3_commits(a,s)},
dm(a,b){var s=b==null?null:b
return this.d.dart_sqlite3_rollbacks(a,s)}}
A.ia.prototype={
$1(a){a.ij(this.a)},
$S:61}
A.ib.prototype={
$1(a){return this.a.d.sqlite3session_delete(a)},
$S:4}
A.ic.prototype={
$1(a){return this.a.d.sqlite3_close_v2(a)},
$S:4}
A.id.prototype={
$1(a){return this.a.d.sqlite3_finalize(a)},
$S:4}
A.cu.prototype={}
A.hC.prototype={
e3(a){var s,r=this,q=r.a
q.start()
r.c=A.a1(q,"message",new A.hG(r),!1,t.m)
s=a.b
if(a.c==null&&s!=null){q=$.dE()
q.toString
A.d0(q,s,null,null,!1).b8(new A.hH(r),t.P)}},
bY(a){return this.ey(a)},
ey(a){var s=0,r=A.h(t.H),q=this
var $async$bY=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:A.px(a,new A.hD(q),q.gh1(),new A.hE(q),new A.hF(q))
return A.e(null,r)}})
return A.f($async$bY,r)},
bb(a,b,c){return this.dT(a,b,c,c)},
dT(a,b,c,d){var s=0,r=A.h(d),q,p=this,o,n,m
var $async$bb=A.i(function(e,f){if(e===1)return A.d(f,r)
for(;;)switch(s){case 0:if((p.b.a.a&30)!==0)throw A.c(A.mT(null))
o=p.e++
n=new A.j($.m,t._)
p.f.q(0,o,new A.D(n,t.G))
a.i=o
p.a.postMessage(a,A.ck(a))
s=3
return A.b(n,$async$bb)
case 3:m=f
if(J.M(m.t,b.b)){q=c.a(m)
s=1
break}else throw A.c(A.nF(m))
case 1:return A.e(q,r)}})
return A.f($async$bb,r)},
eD(a){var s,r,q=this,p=q.b
if((p.a.a&30)!==0)return
q.a.postMessage("_disconnect")
s=q.c
if(s!=null)s.p()
s=q.d
if(s!=null)s.p()
for(s=q.f,r=new A.bK(s,s.r,s.e);r.k();)r.d.G(new A.dN(a))
s.V(0)
p.L()},
d1(){return this.eD(null)}}
A.hG.prototype={
$1(a){if(a.data=="_disconnect"){this.a.d1()
return}this.a.bY(A.W(a.data))},
$S:1}
A.hH.prototype={
$1(a){this.a.d1()
a.a.L()},
$S:62}
A.hF.prototype={
$1(a){var s=this.a.f.t(0,a.i)
if(s!=null)s.B(a)},
$S:8}
A.hE.prototype={
$1(a){return this.dO(a)},
dO(a1){var s=0,r=A.h(t.P),q=1,p=[],o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0
var $async$$1=A.i(function(a2,a3){if(a2===1){p.push(a3)
s=q}for(;;)switch(s){case 0:f=null
e=a1.i
d=n.a
c=d.r
b=v.G
a=new b.AbortController()
c.q(0,e,a)
m=a
q=3
j=d.fp(a1,m.signal)
s=6
return A.b(t.em.b(j)?j:A.cb(j,t.m),$async$$1)
case 6:f=a3
o.push(5)
s=4
break
case 3:q=2
a0=p.pop()
l=A.Z(a0)
k=A.X(a0)
if(!(l instanceof A.b3)){b.console.error("Error in worker: "+J.aK(l))
b.console.error("Original trace: "+A.r(k))}b=l
if(b instanceof A.bT){h=A.n5(b)
g=0}else{g=b instanceof A.b3?1:null
h=null}f={e:J.aK(b),s:g,r:h,i:e,t:"errorResponse"}
o.push(5)
s=4
break
case 2:o=[1]
case 4:q=1
c.t(0,e)
s=o.pop()
break
case 5:c=f
d.a.postMessage(c,A.ck(c))
return A.e(null,r)
case 1:return A.d(p.at(-1),r)}})
return A.f($async$$1,r)},
$S:63}
A.hD.prototype={
$1(a){var s=this.a.r.t(0,a.i)
if(s!=null)s.abort()},
$S:8}
A.dN.prototype={
i(a){return"Channel to database worker is closed: "+A.r(this.a)}}
A.fM.prototype={
a_(a){return this.he(a)},
he(a){var s=0,r=A.h(t.n),q
var $async$a_=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:q=A.ij(a,null)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$a_,r)}}
A.dR.prototype={}
A.fm.prototype={}
A.bn.prototype={}
A.e_.prototype={
bB(){var s=0,r=A.h(t.H),q=this
var $async$bB=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:s=!q.c?2:3
break
case 2:s=4
return A.b(q.a.hm(q.b),$async$bB)
case 4:case 3:return A.e(null,r)}})
return A.f($async$bB,r)},
cr(){var s=0,r=A.h(t.H),q=this
var $async$cr=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:if(!q.c)q.a.m()
return A.e(null,r)}})
return A.f($async$cr,r)}}
A.hh.prototype={
hx(a){var s=this.a,r=this.d
if(this.c)return s.transfer(r)
else return s.slice(0,r)},
eo(a){var s,r,q,p=this,o=p.b
for(s=o;s<a;){s*=2
p.b=s}if(p.c)p.a=p.a.transfer(s)
else{r=v.G
q=new r.ArrayBuffer(s)
new r.Uint8Array(q,0,p.b).set(new r.Uint8Array(p.a,0,o))
p.a=q}}}
A.io.prototype={
$1(a){var s=new A.j($.m,t.D),r=new A.az(new A.D(s,t.F))
this.a.a=r
this.b.B(r)
return A.nf(s)},
$S:64}
A.ip.prototype={
$2(a,b){var s,r,q
A.W(a)
s=J.M(a.name,"AbortError")
r=this.a.a
if(r!=null){if((r.a.a.a&30)===0){q=this.b
if(q!=null)q.$0()}}else{q=this.c
if(s)q.ad(new A.b3("Operation was cancelled"),b)
else q.ad(a,b)}return null},
$S:65}
A.az.prototype={}
A.dT.prototype={
gfb(){if(this.c.a)return!1
return!this.d||this.f!=null},
ao(a){return this.e9(a)},
e9(a){var s=0,r=A.h(t.H),q=1,p=[],o=this,n,m,l,k,j,i
var $async$ao=A.i(function(b,c){if(b===1){p.push(c)
s=q}for(;;)switch(s){case 0:j=$.dE()
j.toString
n=j
m=null
l=null
q=3
s=6
return A.b(A.d0(n,o.a,null,o.gez(),!0),$async$ao)
case 6:m=c
s=7
return A.b(A.d0(n,o.b,a,null,!1),$async$ao)
case 7:l=c
j=o.e
j=j==null?null:j.bB()
s=8
return A.b(j instanceof A.j?j:A.cb(j,t.H),$async$ao)
case 8:o.f=new A.T(m,l)
q=1
s=5
break
case 3:q=2
i=p.pop()
j=m
if(j!=null)j.a.L()
j=l
if(j!=null)j.a.L()
throw i
s=5
break
case 2:s=1
break
case 5:return A.e(null,r)
case 1:return A.d(p.at(-1),r)}})
return A.f($async$ao,r)},
eA(){this.dH()},
co(a,b,c){return this.c.bH(new A.h_(this,a,b,c),b,c)},
dH(){return this.c.cv(new A.h0(this),t.H)}}
A.h_.prototype={
$0(){var s,r=this,q=r.a
if(!q.d||q.f!=null)return r.b.$0()
s=r.d
return q.ao(r.c).b8(new A.fZ(r.b,s),s)},
$S(){return this.d.h("0/()")}}
A.fZ.prototype={
$1(a){return this.a.$0()},
$S(){return this.b.h("0/(~)")}}
A.h0.prototype={
$0(){var s,r,q,p=this.a,o=p.f
if(o!=null){s=o.a
r=o.b
q=p.e
if(q!=null)q.cr()
s.a.L()
r.a.L()
p.f=null}},
$S:2}
A.cK.prototype={
bH(a,b,c){return this.hA(a,b,c,c)},
cv(a,b){return this.bH(a,null,b)},
hA(a,b,c,d){var s=0,r=A.h(d),q,p=this,o,n,m,l,k,j,i,h,g
var $async$bH=A.i(function(e,f){if(e===1)return A.d(f,r)
for(;;)switch(s){case 0:h={}
g=b==null
if(J.M(g?null:b.aborted,!0))throw A.c(B.j)
h.a=!1
o=new A.hx(h,p)
if(!p.a){h.a=p.a=!0
q=A.e1(a,c).J(o)
s=1
break}else{n={}
m=new A.j($.m,c.h("j<0>"))
l=new A.D(m,c.h("D<0>"))
n.a=null
h=new A.hw(h,n,l,a,c)
if(!g)n.a=A.a1(b,"abort",new A.hv(n,p,l,h),!1,t.m)
g=p.b
n=g.a
k=g.c
n[k]=h
n=n.length
k=(k+1&n-1)>>>0
g.c=k
if(g.b===k){j=A.hr(n*2,null,!1,g.$ti.h("1?"))
h=g.a
n=g.b
i=h.length-n
B.b.E(j,0,i,h,n)
B.b.E(j,i,i+g.b,g.a,0)
g.b=0
g.c=g.a.length
g.a=j}++g.d
q=m.J(o)
s=1
break}case 1:return A.e(q,r)}})
return A.f($async$bH,r)}}
A.hx.prototype={
$0(){var s,r,q,p
if(!this.a.a)return
s=this.b
r=s.b
if(!r.gaH(0)){s=r.b
if(s===r.c)A.w(A.e5());++r.d
q=r.a
p=q[s]
if(p==null)p=r.$ti.c.a(p)
q[s]=null
r.b=(s+1&q.length-1)>>>0
p.$0()}else s.a=!1},
$S:0}
A.hw.prototype={
$0(){var s,r=this
r.a.a=!0
s=r.b.a
if(s!=null)s.p()
r.c.B(A.e1(r.d,r.e))},
$S:0}
A.hv.prototype={
$1(a){var s,r=this
r.a.a.p()
s=r.c
if((s.a.a&30)===0){r.b.b.t(0,r.d)
s.G(B.j)}},
$S:1}
A.b9.prototype={
gdJ(){var s,r,q,p,o,n=this,m=t.s,l=A.t([],m)
for(s=n.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.Q)(s),++q){p=s[q]
B.b.a3(l,A.t([p.a.b,p.b],m))}o={}
o.a=l
o.b=n.b
o.c=n.c
o.d=n.e
o.e=!1
o.f=!1
o.g=n.d
return o}}
A.h5.prototype={
$1(a){if(a!=null)return A.dz(a)
return null},
$S:66}
A.ed.prototype={
Y(){return"MessageType."+this.b}}
A.hJ.prototype={
fp(a,b){var s,r,q,p=this,o=null
switch(a.t){case"open":return p.br(a,b)
case"connect":return p.cg(a,b)
case"custom":return p.aE(a,b)
case"fileSystemExists":return p.b3(a,b)
case"fileSystemFlush":return p.b4(a,b)
case"fileSystemAccess":return p.b2(a,b)
case"runQuery":return p.bu(a,b)
case"exclusiveLock":return p.bq(a,b)
case"releaseLock":s=p.N(a)
r=a.z
q=s.f
if((q==null?o:q.a)!==r)A.w(A.x("Lock to be released is not active."))
q.b.L()
s.f=null
return{r:null,i:a.i,t:"simpleSuccessResponse"}
case"closeDatabase":return p.bo(a,b)
case"openAdditionalConnection":return p.bs(a,b)
case"updateRequest":return p.bv(a,b)
case"rollbackRequest":return p.bt(a,b)
case"commitRequest":return p.bp(a,b)
case"dedicatedCompatibilityCheck":return p.av(a,b)
case"sharedCompatibilityCheck":return p.av(a,b)
case"dedicatedInSharedCompatibilityCheck":return p.av(a,b)
default:r=A.kL(new A.ah(!1,o,o,"Unsupported request "+A.r(a.t)),o)
q=new A.j($.m,t.gp)
q.a2(r)
return q}}}
A.aN.prototype={
Y(){return"FileSystemImplementation."+this.b}}
A.am.prototype={
Y(){return"TypeCode."+this.b},
fe(a){var s=null
switch(this.a){case 0:s=A.w(A.U("Unsupported type code",null))
break
case 1:a=A.an(A.bx(a))
s=a
break
case 2:s=A.nq(t.V.a(a))
break
case 3:A.bx(a)
s=a
break
case 4:A.dz(a)
s=a
break
case 5:t.Z.a(a)
s=a
break
case 7:A.bw(a)
s=a
break
case 6:break}return s}}
A.aM.prototype={
dh(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e="binding parameter"
a.be()
s=a.a
r=s.c
s=s.b
q=r.d
p=q.sqlite3_bind_parameter_count(s)
o=this.a
n=o.length
if(n!==p)throw A.c(A.U("Expected "+A.r(p)+" parameters, got "+A.r(n),null))
a.e=this
for(p=this.c,m=t.Z,l=t.V,k=0;k<n;k=h){j=p[k]
i=j>=8?B.n:B.C[j]
h=k+1
g=o[k]
switch(i.a){case 1:j=q.sqlite3_bind_int64(s,h,A.ho(A.an(A.bx(g))))
if(j!==0)a.a1(j,e)
break
case 2:j=q.sqlite3_bind_int64(s,h,l.a(g))
if(j!==0)a.a1(j,e)
break
case 3:j=q.sqlite3_bind_double(s,h,A.bx(g))
if(j!==0)a.a1(j,e)
break
case 4:f=B.e.af(A.dz(g))
j=q.dart_sqlite3_bind_text(s,h,r.cc(f),f.length)
if(j!==0)a.a1(j,e)
break
case 5:m.a(g)
j=q.dart_sqlite3_bind_blob(s,h,r.cc(g),g.length)
if(j!==0)a.a1(j,e)
break
case 6:j=q.sqlite3_bind_null(s,h)
if(j!==0)a.a1(j,e)
break
case 7:j=q.sqlite3_bind_int64(s,h,A.ho(A.bw(g)?1:0))
if(j!==0)a.a1(j,e)
break
case 0:throw A.c(A.bX("Unknown type code"))}}},
gj(a){return this.a.length},
n(a,b){var s=this.c[b],r=s>=8?B.n:B.C[s]
return r.fe(this.a[b])},
q(a,b,c){this.f0()},
f0(){throw A.c(A.bX("decodeValues list is unmodifiable"))}}
A.k4.prototype={
$1(a){this.b.transaction.abort()
this.a.a=!1},
$S:8}
A.fc.prototype={
$1(a){this.a.B(this.c.a(this.b.result))},
$S:1}
A.fd.prototype={
$1(a){var s=this.b.error
if(s==null)s=a
this.a.G(s)},
$S:1}
A.fg.prototype={
$1(a){this.a.B(this.c.a(this.b.result))},
$S:1}
A.fh.prototype={
$1(a){var s=this.b.error
if(s==null)s=a
this.a.G(s)},
$S:1}
A.fi.prototype={
$1(a){var s=this.b.error
if(s==null)s=a
this.a.G(s)},
$S:1}
A.hB.prototype={
fL(){var s,r,q,p
for(s=this.b,r=new A.bK(s,s.r,s.e);r.k();){q=r.d
if(!q.r){q.r=!0
if(!q.f){p=q.a
p.c.d.sqlite3_reset(p.b)
q.f=!0}q=q.a
p=q.c
p.d.sqlite3_finalize(q.b)
p=p.w
if(p!=null){p=p.a
if(p!=null)p.unregister(q.d)}}}s.V(0)}}
A.cz.prototype={
Y(){return"FileType."+this.b}}
A.aT.prototype={
Y(){return"StorageMode."+this.b}}
A.cS.prototype={
i(a){return"Remote error: "+this.a}}
A.b3.prototype={}
A.jZ.prototype={
$1(a){return A.W(a.data)},
$S:68}
A.dr.prototype={
p(){var s=this.a
if(s!=null)s.p()
this.a=null}}
A.c4.prototype={
m(){var s=0,r=A.h(t.H),q=this,p,o,n
var $async$m=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:q.c.p()
q.d.p()
q.e.p()
for(p=q.w,o=p.length,n=0;n<p.length;p.length===o||(0,A.Q)(p),++n)p[n].abort()
B.b.V(p)
p=q.f
if(p!=null)p.b.L()
s=2
return A.b(q.a.b1(),$async$m)
case 2:return A.e(null,r)}})
return A.f($async$m,r)},
d6(a){var s=new v.G.AbortController()
a.onabort=A.eU(new A.iT(s))
this.w.push(s)
return s},
bG(a,b,c,d){var s,r,q,p=this,o=null
if(a==null){s=p.a.f
if(!s.gfb()){r=p.d6(b)
o=s.co(c,r.signal,d).J(new A.iX(p,r))}}else{s=p.f
if((s==null?null:s.a)!==a)throw A.c(A.x("Requested operation on inactive lock state."))}if(o==null)o=A.e1(c,d)
q=p.a.z
return q instanceof A.aO?o.J(q.gfR()):o},
hl(a){var s=this,r=s.d6(a),q=new A.j($.m,t.B),p=new A.at(q,t.bS),o=t.H
A.ks(s.a.f.co(new A.iU(s,p),r.signal,o),new A.iV(p),o,t.K)
return q.J(new A.iW(s,r))}}
A.iT.prototype={
$0(){return this.a.abort()},
$S:0}
A.iX.prototype={
$0(){B.b.t(this.a.w,this.b)},
$S:2}
A.iU.prototype={
$0(){var s=this.a,r=s.r++,q=new A.j($.m,t.D)
s.f=new A.T(r,new A.at(q,t.h))
this.b.B(r)
return q},
$S:5}
A.iV.prototype={
$2(a,b){var s=this.a
if((s.a.a&30)===0)s.ad(a,b)},
$S:13}
A.iW.prototype={
$0(){B.b.t(this.a.w,this.b)},
$S:2}
A.c2.prototype={
e5(a,b,c){this.b.a.J(new A.iH(this))},
av(a,b){return this.ep(a,b)},
ep(a,b){var s=0,r=A.h(t.m),q,p=this
var $async$av=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:s=3
return A.b(p.w.dj(a),$async$av)
case 3:q={r:d.gdJ(),i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$av,r)},
cg(a,b){return this.fU(a,b)},
fU(a,b){var s=0,r=A.h(t.m),q,p=this,o,n
var $async$cg=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:n=p.w.gd0()
n.toString
o={r:a.r,i:0,d:null,t:"connect"}
n.a.postMessage(o,A.ck(o))
q={r:null,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$cg,r)},
aE(a,b){return this.fV(a,b)},
fV(a,b){var s=0,r=A.h(t.m),q,p=this,o,n,m,l,k
var $async$aE=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:k=a.d
s=k!=null?3:5
break
case 3:o=p.cV(k)
n=a.z
m=a.r
s=7
return A.b(o.a.ga0(),$async$aE)
case 7:s=6
return A.b(d.aF(p,new A.fm(new A.iK(o,n,b),m)),$async$aE)
case 6:l=d
s=4
break
case 5:s=8
return A.b(p.w.b.aF(p,new A.dR(a)),$async$aE)
case 8:l=d
case 4:q={r:l,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$aE,r)},
br(a,b){return this.h3(a,b)},
h3(a,b){var s=0,r=A.h(t.m),q,p=this
var $async$br=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:s=3
return A.b(p.w.y.cv(new A.iN(p,a),t.m),$async$br)
case 3:q=d
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$br,r)},
bu(a,b){return this.h6(a,b)},
h6(a,b){var s=0,r=A.h(t.m),q,p=this,o,n,m
var $async$bu=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
n=o.a
s=3
return A.b(n.ga0(),$async$bu)
case 3:m=d
q=o.bG(a.z,b,new A.iQ(m,a,n),t.m)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bu,r)},
bq(a,b){return this.fY(a,b)},
fY(a,b){var s=0,r=A.h(t.m),q,p=this
var $async$bq=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:s=3
return A.b(p.N(a).hl(b),$async$bq)
case 3:q={r:d,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bq,r)},
bp(a,b){return this.fT(a,b)},
fT(a,b){var s=0,r=A.h(t.m),q,p=this,o,n
var $async$bp=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
n=o.e
s=a.a?3:5
break
case 3:s=6
return A.b(p.an(n,new A.iJ(p,o),a),$async$bp)
case 6:q=d
s=1
break
s=4
break
case 5:n.p()
q={r:null,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 4:case 1:return A.e(q,r)}})
return A.f($async$bp,r)},
bt(a,b){return this.h5(a,b)},
h5(a,b){var s=0,r=A.h(t.m),q,p=this,o,n
var $async$bt=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
n=o.d
s=a.a?3:5
break
case 3:s=6
return A.b(p.an(n,new A.iP(p,o),a),$async$bt)
case 6:q=d
s=1
break
s=4
break
case 5:n.p()
q={r:null,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 4:case 1:return A.e(q,r)}})
return A.f($async$bt,r)},
bv(a,b){return this.h7(a,b)},
h7(a,b){var s=0,r=A.h(t.m),q,p=this,o,n
var $async$bv=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
n=o.c
s=a.a?3:5
break
case 3:s=6
return A.b(p.an(n,new A.iS(p,o),a),$async$bv)
case 6:q=d
s=1
break
s=4
break
case 5:n.p()
q={r:null,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 4:case 1:return A.e(q,r)}})
return A.f($async$bv,r)},
bs(a,b){return this.h4(a,b)},
h4(a,b){var s=0,r=A.h(t.m),q,p=this,o,n,m
var $async$bs=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:m=p.N(a).a;++m.w
s=3
return A.b(A.k5(),$async$bs)
case 3:o=d
n=o.a
p.w.cL(o.b).x.push(A.lG(m,0))
q={r:n,i:a.i,t:"endpointResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bs,r)},
bo(a,b){return this.fS(a,b)},
fS(a,b){var s=0,r=A.h(t.m),q,p=this,o
var $async$bo=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
B.b.t(p.x,o)
s=3
return A.b(o.m(),$async$bo)
case 3:q={r:null,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bo,r)},
b4(a,b){return this.h0(a,b)},
h0(a,b){var s=0,r=A.h(t.m),q,p=this,o
var $async$b4=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:s=3
return A.b(p.N(a).a.ga7(),$async$b4)
case 3:o=d
s=o instanceof A.aO?4:5
break
case 4:s=6
return A.b(o.dw(),$async$b4)
case 6:case 5:q={r:null,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$b4,r)},
b2(a,b){return this.fZ(a,b)},
fZ(a,b){var s=0,r=A.h(t.m),q,p=this,o,n,m,l,k,j
var $async$b2=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
n=B.D[a.f]
m=a.b
l=o
k=b
j=A
s=4
return A.b(o.a.ga7(),$async$b2)
case 4:s=3
return A.b(l.bG(null,k,new j.iL(d,n,m,a),t.m),$async$b2)
case 3:q=d
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$b2,r)},
b3(a,b){return this.h_(a,b)},
h_(a,b){var s=0,r=A.h(t.m),q,p=this,o,n,m,l
var $async$b3=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:o=p.N(a)
n=o
m=b
l=A
s=4
return A.b(o.a.ga7(),$async$b3)
case 4:s=3
return A.b(n.bG(null,m,new l.iM(d,a),t.y),$async$b3)
case 3:q={r:d,i:a.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$b3,r)},
an(a,b,c){return this.e_(a,b,c)},
e_(a,b,c){var s=0,r=A.h(t.m),q,p
var $async$an=A.i(function(d,e){if(d===1)return A.d(e,r)
for(;;)switch(s){case 0:s=a.a==null?3:4
break
case 3:p=a
s=5
return A.b(b.$0(),$async$an)
case 5:p.a=e
case 4:q={r:null,i:c.i,t:"simpleSuccessResponse"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$an,r)},
h2(a){},
bl(a){var s=0,r=A.h(t.X),q,p=this
var $async$bl=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:s=3
return A.b(p.bb({r:a,z:null,i:0,d:null,t:"custom"},B.a9,t.m),$async$bl)
case 3:q=c.r
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$bl,r)},
cV(a){return B.b.dv(this.x,new A.iG(a))},
N(a){var s=a.d
if(s!=null)return this.cV(s)
else throw A.c(A.U("Request requires database id",null))},
$il6:1}
A.iH.prototype={
$0(){var s=0,r=A.h(t.H),q=this,p,o,n
var $async$$0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:p=q.a.x,o=p.length,n=0
case 2:if(!(n<p.length)){s=4
break}s=5
return A.b(p[n].m(),$async$$0)
case 5:case 3:p.length===o||(0,A.Q)(p),++n
s=2
break
case 4:B.b.V(p)
return A.e(null,r)}})
return A.f($async$$0,r)},
$S:5}
A.iK.prototype={
$1$1(a,b){return this.a.bG(this.b,this.c,a,b)},
$1(a){return this.$1$1(a,t.z)},
$S:69}
A.iN.prototype={
$0(){var s=0,r=A.h(t.m),q,p=2,o=[],n=this,m,l,k,j,i,h,g
var $async$$0=A.i(function(a,b){if(a===1){o.push(b)
s=p}for(;;)switch(s){case 0:j=n.a
i=j.w
h=n.b
s=3
return A.b(i.a_(h.u),$async$$0)
case 3:m=null
l=null
p=5
m=i.fQ(h.d,A.na(h.s),h.c,h.a)
s=8
return A.b(h.o?m.ga7():m.ga0(),$async$$0)
case 8:l=A.lG(m,null)
j.x.push(l)
i={r:m.b,i:h.i,t:"simpleSuccessResponse"}
q=i
s=1
break
p=2
s=7
break
case 5:p=4
g=o.pop()
s=m!=null?9:10
break
case 9:B.b.t(j.x,l)
s=11
return A.b(m.b1(),$async$$0)
case 11:case 10:throw g
s=7
break
case 4:s=2
break
case 7:case 1:return A.e(q,r)
case 2:return A.d(o.at(-1),r)}})
return A.f($async$$0,r)},
$S:70}
A.iQ.prototype={
$0(){var s,r,q,p,o=null,n="This database has already been closed",m=this.a.a,l=this.b
if(l.c&&m.gb0())throw A.c(A.x("Database is not in a transaction"))
s=l.p
r=l.v
r.toString
q=new A.aM(s,r,A.ad(r,0,o))
s=this.c
if(l.r){p=s.dS(m,l.s,q)
p.i=l.i
p.x=m.gb0()
if(m.w)A.w(A.x(n))
l=m.b
p.y=A.bJ(l.a.d.sqlite3_last_insert_rowid(l.b))
return p}else{s.fN(m,l.s,q)
s=m.gb0()
if(m.w)A.w(A.x(n))
r=m.b
return A.md(s,o,A.bJ(r.a.d.sqlite3_last_insert_rowid(r.b)),l.i,o,o,o)}},
$S:16}
A.iJ.prototype={
$0(){var s=0,r=A.h(t.w),q,p=this,o
var $async$$0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:o=p.b
s=3
return A.b(o.a.ga0(),$async$$0)
case 3:q=b.a.bS().gaN().ah(new A.iI(p.a,o))
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$0,r)},
$S:25}
A.iI.prototype={
$1(a){var s={d:this.b.b,t:"notifyCommit"}
this.a.a.postMessage(s,A.ck(s))},
$S:12}
A.iP.prototype={
$0(){var s=0,r=A.h(t.w),q,p=this,o
var $async$$0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:o=p.b
s=3
return A.b(o.a.ga0(),$async$$0)
case 3:q=b.a.eS().gaN().ah(new A.iO(p.a,o))
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$0,r)},
$S:25}
A.iO.prototype={
$1(a){var s={d:this.b.b,t:"notifyRollback"}
this.a.a.postMessage(s,A.ck(s))},
$S:12}
A.iS.prototype={
$0(){var s=0,r=A.h(t.aY),q,p=this,o
var $async$$0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:o=p.b
s=3
return A.b(o.a.ga0(),$async$$0)
case 3:q=b.a.dc().gaN().ah(new A.iR(p.a,o))
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$0,r)},
$S:73}
A.iR.prototype={
$1(a){var s={k:a.a.a,u:a.b,r:a.c,d:this.b.b,t:"notifyUpdate"}
this.a.a.postMessage(s,A.ck(s))},
$S:26}
A.iL.prototype={
$0(){var s,r,q,p=this,o=p.a.am(new A.cU(A.lX(p.b)),4).a
try{q=p.c
if(q!=null){s=q
o.b9(s.byteLength)
o.aK(A.ad(s,0,null),0)
q={r:null,i:p.d.i,t:"simpleSuccessResponse"}
return q}else{q=o.aJ()
r=new Uint8Array(q)
o.bL(r,0)
q={r:t.a.a(J.mL(r)),i:p.d.i,t:"simpleSuccessResponse"}
return q}}finally{o.bJ()}},
$S:16}
A.iM.prototype={
$0(){return this.a.bI(A.lX(B.D[this.b.f]),0)===1},
$S:75}
A.iG.prototype={
$1(a){return a.b===this.a},
$S:76}
A.dU.prototype={
ga7(){var s=0,r=A.h(t.fL),q,p=this,o
var $async$ga7=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:o=p.y
s=3
return A.b(o==null?p.y=A.e1(new A.h3(p),t.H):o,$async$ga7)
case 3:o=p.z
o.toString
q=o
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$ga7,r)},
ga0(){var s=0,r=A.h(t.u),q,p=this,o
var $async$ga0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:o=p.x
s=3
return A.b(o==null?p.x=A.e1(new A.h2(p),t.u):o,$async$ga0)
case 3:q=b
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$ga0,r)},
b1(){var s=0,r=A.h(t.H),q=this
var $async$b1=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:s=--q.w===0?2:3
break
case 2:s=4
return A.b(q.m(),$async$b1)
case 4:case 3:return A.e(null,r)}})
return A.f($async$b1,r)},
m(){var s=0,r=A.h(t.H),q=this,p,o,n,m,l,k,j
var $async$m=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:j=q.a.r
j.toString
s=2
return A.b(j,$async$m)
case 2:p=b
o=q.x
s=o!=null?3:4
break
case 3:s=5
return A.b(o,$async$m)
case 5:n=b
j=q.r
if(j!=null)j.fL()
n.a.m()
m=q.z
if(m!=null){j=p.a
l=j.b
A.lb(m)
k=l.a.get(m)
if(k==null)A.w(A.x("vfs has not been registered"))
l.q(0,m,null)
j.a.d.dart_sqlite3_unregister_vfs(k)}case 4:j=q.Q
j=j==null?null:j.$0()
s=6
return A.b(j instanceof A.j?j:A.cb(j,t.H),$async$m)
case 6:q.f.dH()
return A.e(null,r)}})
return A.f($async$m,r)},
d2(a,b){var s,r,q,p,o=this.r,n=o==null
if(n)s=null
else{r=o.b
q=r.t(0,b)
if(q!=null)r.q(0,b,q)
s=q}if(s!=null)return new A.T(s,!0)
p=a.dE(b,!0)
if(!n){p.be()
n=p.a
n=n.c.d.sqlite3_stmt_isexplain(n.b)===0}else n=!1
if(n){n=o.b
if(n.a===o.a)n.t(0,new A.aA(n,A.B(n).h("aA<1>")).ga5(0)).m()
n.q(0,p.d,p)
return new A.T(p,!0)}return new A.T(p,!1)},
fN(a,b,c){var s,r,q
if(c.gj(0)===0)return a.fM(b,B.a6)
else{s=null
r=null
q=this.d2(a,b)
s=q.a
r=q.b
try{s.fO(new A.cv(c.gdg()))}finally{if(r)s.b7()
else s.m()}}},
dS(a,b,c){var s,r=null,q=null,p=this.d2(a,b)
r=p.a
q=p.b
try{s=A.nG(r,c)
return s}finally{if(q)r.b7()
else r.m()}}}
A.h3.prototype={
$0(){var s=0,r=A.h(t.H),q=this,p,o,n,m,l,k
var $async$$0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:l=q.a
k=l.d
case 2:switch(k.a){case 0:s=4
break
case 1:s=5
break
case 2:s=6
break
case 3:s=7
break
case 4:s=8
break
default:s=3
break}break
case 4:s=9
return A.b(A.hM("drift_db/"+l.c,"vfs-web-"+l.b),$async$$0)
case 9:p=b
l.z=p
l.Q=p.gbj()
s=3
break
case 5:case 6:s=10
return A.b(A.e0("drift_db/"+l.c,k===B.l,"vfs-web-"+l.b),$async$$0)
case 10:o=b
l.f.e=o
n=o.a
l.z=n
l.Q=n.gbj()
s=3
break
case 7:s=11
return A.b(A.e4(l.c,"vfs-web-"+l.b,!1),$async$$0)
case 11:m=b
l.z=m
l.Q=m.gbj()
s=3
break
case 8:l.z=A.kt("vfs-web-"+l.b,null)
s=3
break
case 3:return A.e(null,r)}})
return A.f($async$$0,r)},
$S:5}
A.h2.prototype={
$0(){var s=0,r=A.h(t.u),q,p=this,o,n,m,l,k,j
var $async$$0=A.i(function(a,b){if(a===1)return A.d(b,r)
for(;;)switch(s){case 0:k=p.a
j=k.a.r
j.toString
s=3
return A.b(j,$async$$0)
case 3:o=b
s=4
return A.b(k.ga7(),$async$$0)
case 4:n=b
o.dA()
j=o.a
m=j.b
A.lb(n)
if(m.a.get(n)!=null)A.w(A.x("vfs has already been registered"))
j=j.a
l=j.d.dart_sqlite3_register_vfs(j.b_(B.e.af(n.a),1),n,0)
if(l===0)A.w(A.x("could not register vfs"))
m.q(0,n,l)
s=5
return A.b(k.f.co(new A.h1(k,o),null,t.u),$async$$0)
case 5:q=b
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$0,r)},
$S:27}
A.h1.prototype={
$0(){var s=this.a
return s.a.b.cp(this.b,"/database","vfs-web-"+s.b,s.e)},
$S:27}
A.iq.prototype={
gd0(){var s,r=this,q=r.Q
if(q===$){s=r.a.b.dW()
r.Q!==$&&A.pT()
r.Q=s
q=s}return q},
aG(){var s=0,r=A.h(t.H),q=1,p=[],o=[],n=this,m,l,k,j,i,h
var $async$aG=A.i(function(a,b){if(a===1){p.push(b)
s=q}for(;;)switch(s){case 0:h=new A.bu(A.eX(A.oH(n.a),"stream",t.K))
q=2
j=v.G
case 5:s=7
return A.b(h.k(),$async$aG)
case 7:if(!b){s=6
break}m=h.gl()
s=J.M(m.t,"connect")?8:10
break
case 8:i=m.r
l=new A.cu(i.port,i.lockName,null)
n.cL(l)
s=9
break
case 10:s=A.pH(m.t)?11:12
break
case 11:s=13
return A.b(n.dj(m),$async$aG)
case 13:k=b
j.postMessage(k.gdJ())
case 12:case 9:s=5
break
case 6:o.push(4)
s=3
break
case 2:o=[1]
case 3:q=1
s=14
return A.b(h.p(),$async$aG)
case 14:s=o.pop()
break
case 4:return A.e(null,r)
case 1:return A.d(p.at(-1),r)}})
return A.f($async$aG,r)},
cL(a){var s=this,r=A.nY(a,s.d++,s)
s.c.push(r)
r.b.a.J(new A.ir(s,r))
return r},
dj(a){return this.x.cv(new A.is(this,a),t.d)},
a_(a){return this.hf(a)},
hf(a){var s=0,r=A.h(t.H),q=this,p,o,n,m
var $async$a_=A.i(function(b,c){if(b===1)return A.d(c,r)
for(;;)switch(s){case 0:n=v.G
m=new n.URL(a,A.W(n.location).href).href
n=q.r
s=n!=null?2:4
break
case 2:p=q.w
if(p!==m)throw A.c(A.x("Workers only support a single sqlite3 wasm module, provided different URI (has "+A.r(p)+", got "+m+")"))
s=5
return A.b(t.bU.b(n)?n:A.cb(n,t.ex),$async$a_)
case 5:s=3
break
case 4:o=A.ks(q.b.a_(m),new A.it(q),t.n,t.K)
q.r=o
s=6
return A.b(o,$async$a_)
case 6:q.w=m
case 3:return A.e(null,r)}})
return A.f($async$a_,r)},
fQ(a,b,c,d){var s,r,q,p,o,n
for(s=this.e,r=new A.bK(s,s.r,s.e);r.k();){q=r.d
p=q.w
if(p!==0&&q.c===a&&q.d===b){q.w=p+1
return q}}r=this.f++
q="pkg-sqlite3-web-"+a
p=b===B.l||b===B.z
o=A.kx(t.L)
n=c===0?null:new A.hB(c,A.nt(t.N,t.eT))
n=new A.dU(this,r,a,b,d,new A.dT(q+"-outer",q,new A.cK(o),p),n)
s.q(0,r,n)
return n}}
A.ir.prototype={
$0(){var s=this.a,r=s.c
B.b.t(r,this.b)
if(r.length===0)s.a.m()
return null},
$S:0}
A.is.prototype={
$0(){var s=0,r=A.h(t.d),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
var $async$$0=A.i(function(a0,a1){if(a0===1)return A.d(a1,r)
for(;;)switch(s){case 0:d=p.b
c=d.d
s=J.M(d.t,"dedicatedCompatibilityCheck")||J.M(d.t,"dedicatedInSharedCompatibilityCheck")?3:5
break
case 3:s=6
return A.b(A.b0(),$async$$0)
case 6:o=a1
n=o.a
m=o.b
l=m
k=n
s=4
break
case 5:k=!1
l=!1
case 4:b=J.M(d.t,"dedicatedCompatibilityCheck")||J.M(d.t,"sharedCompatibilityCheck")
if(b){s=7
break}else a1=b
s=8
break
case 7:s=9
return A.b(A.eW(),$async$$0)
case 9:case 8:j=a1
i=A.cG(t.ab)
s=J.M(d.t,"sharedCompatibilityCheck")?10:12
break
case 10:h=p.a.gd0()
g=h!=null
s=g?13:14
break
case 13:d={d:c,i:0,t:"dedicatedInSharedCompatibilityCheck"}
f=A.ck(d)
n=h.a
n.postMessage(d,f)
b=A
a=A
s=15
return A.b(new A.c9(n,"message",!1,t.Y).ga5(0),$async$$0)
case 15:e=b.mZ(a.W(a1.data))
k=e.c
l=e.d
i.a3(0,e.a)
case 14:s=11
break
case 12:g=!1
case 11:s=k?16:17
break
case 16:b=J
s=18
return A.b(A.cm(),$async$$0)
case 18:d=b.ap(a1)
case 19:if(!d.k()){s=20
break}i.F(0,new A.T(B.G,d.gl()))
s=19
break
case 20:case 17:s=j&&c!=null?21:22
break
case 21:s=23
return A.b(A.k3(c),$async$$0)
case 23:if(a1)i.F(0,new A.T(B.H,c))
case 22:d=A.cI(i,i.$ti.c)
q=new A.b9(d,g,k,l,j)
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$$0,r)},
$S:78}
A.it.prototype={
$2(a,b){this.a.r=null
throw A.c(a)},
$S:79}
A.dx.prototype={}
A.eA.prototype={
gdz(){return new A.c9(this.a,"message",!1,t.Y)},
m(){return this.a.close()}}
A.eO.prototype={
gdz(){return new A.aH(new A.jF(this),t.c3)},
m(){}}
A.jF.prototype={
$1(a){var s=A.t([],t.W),r=A.t([],t.db)
r.push(A.a1(this.a.a,"connect",new A.jC(new A.jG(s,r,a)),!1,t.m))
a.r=new A.jD(r)},
$S:80}
A.jG.prototype={
$1(a){this.a.push(a)
a.start()
this.b.push(A.a1(a,"message",new A.jE(this.c),!1,t.m))},
$S:1}
A.jE.prototype={
$1(a){this.a.f8(a)},
$S:1}
A.jC.prototype={
$1(a){var s,r=a.ports
r=J.ap(t.q.b(r)?r:new A.ay(r,A.av(r).h("ay<1,l>")))
s=this.a
while(r.k())s.$1(r.gl())},
$S:1}
A.jD.prototype={
$0(){var s,r,q
for(s=this.a,r=s.length,q=0;q<s.length;s.length===r||(0,A.Q)(s),++q)s[q].p()},
$S:2}
A.eB.prototype={
dW(){var s=v.G
if(!("Worker" in s))return null
return new A.j_(new s.Worker(this.a,{name:"sqlite3_worker"}))}}
A.j_.prototype={}
A.i3.prototype={
$1(a){this.a.F(0,a.b)},
$S:26}
A.i0.prototype={
$0(){var s,r,q,p,o,n,m,l,k,j,i
for(s=this.a,r=s.length,q=this.b,p=t.N,o=0;o<s.length;s.length===r||(0,A.Q)(s),++o){n=s[o]
n.b.a3(0,q)
m=n.a
l=m.b
k=(l&1)!==0
if(!(k?(m.gO().e&4)!==0:(l&2)===0)){j=n.b
if(j.a!==0){if(l>=4)A.w(m.a9())
if(k)m.aa(j)
else if((l&3)===0){m=m.aS()
j=new A.aY(j)
i=m.c
if(i==null)m.b=m.c=j
else{i.sai(j)
m.c=j}}n.b=A.cG(p)}}}q.V(0)},
$S:0}
A.i1.prototype={
$0(){this.a.V(0)},
$S:0}
A.hY.prototype={
$1(a){var s,r,q=this,p=q.b
p.push(a)
if(p.length===1){p=q.c
s=p.dc()
r=s.w
s=r==null?s.w=s.cY(!0):r
q.a.a=A.t([s.ah(q.d),p.bS().gaN().ah(new A.hZ(q.e)),p.bS().gaN().ah(new A.i_(q.f))],t.x)}},
$S:17}
A.hZ.prototype={
$1(a){return this.a.$0()},
$S:12}
A.i_.prototype={
$1(a){return this.a.$0()},
$S:12}
A.i4.prototype={
$1(a){var s,r,q=this.b
B.b.t(q,a)
if(q.length===0)for(q=this.a.a,s=q.length,r=0;r<q.length;q.length===s||(0,A.Q)(q),++r)q[r].p()},
$S:17}
A.i2.prototype={
$1(a){var s=new A.bv(a,A.cG(t.N))
this.a.$1(s)
a.f=s.gf6()
a.r=new A.hX(this.b,s)},
$S:82}
A.hX.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.bv.prototype={
f7(){var s=this.b
if(s.a!==0){this.a.F(0,s)
this.b=A.cG(t.N)}}}
A.aL.prototype={
Y(){return"CustomDatabaseMessageKind."+this.b}}
A.f2.prototype={
cp(a,b,c,d){return this.hp(a,b,c,d)},
hp(a,b,c,d){var s=0,r=A.h(t.u),q,p
var $async$cp=A.i(function(e,f){if(e===1)return A.d(f,r)
for(;;)switch(s){case 0:p=a.hn(b,c)
q=new A.dI(p,A.nL(p),A.aB(t.fg,t.bD))
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$cp,r)},
aF(a,b){throw A.c(A.kD(null))}}
A.dI.prototype={
eQ(a,b){if(!a.a){a.a=!0
b.b.a.b8(new A.f3(a),t.P)}},
aF(a,b){return this.fW(a,b)},
fW(a,b){var s=0,r=A.h(t.X),q,p=this,o,n,m,l,k
var $async$aF=A.i(function(c,d){if(c===1)return A.d(d,r)
for(;;)switch(s){case 0:k=A.W(b.a)
case 3:switch(A.la(B.a4,k.rawKind).a){case 0:s=5
break
case 4:s=6
break
case 1:s=7
break
case 2:s=8
break
case 3:s=9
break
default:s=4
break}break
case 5:case 6:throw A.c(A.bX("This is a response, not a request"))
case 7:q=p.a.gb0()
s=1
break
case 8:s=10
return A.b(b.c.$1$1(new A.f4(p,k),t.P),$async$aF)
case 10:s=4
break
case 9:o=k.rawParameters
n=A.bw(o[0])
o=k.rawSql
m=p.c.dF(a,A.pV())
if(n){m.cu()
p.eQ(m,a)
l=A.nX()
l.b=m.b=p.b.ah(new A.f5(l,a,o))}else m.cu()
s=4
break
case 4:q={rawKind:"ok"}
s=1
break
case 1:return A.e(q,r)}})
return A.f($async$aF,r)}}
A.f3.prototype={
$1(a){this.a.cu()},
$S:83}
A.f4.prototype={
$0(){var s,r,q,p,o,n,m,l=null,k=this.b
if(k.requireTransaction&&this.a.a.gb0())throw A.c(A.lA(A.np(A.k9(k,"rawSql")),l,0,"Transaction rolled back by earlier statement. Cannot execute",l,l,l))
s=this.a.a.hr(k.rawSql)
try{k=k.parameters
k=J.ap(t.q.b(k)?k:new A.ay(k,A.av(k).h("ay<1,l>")))
while(k.k()){r=k.gl()
q=s
p=r
o=p.parameters
p=p.parameterTypes
p.toString
n=new Uint8Array(p,0)
if(q.r||q.b.w)A.w(A.x(u.n))
if(!q.f){m=q.a
m.c.d.sqlite3_reset(m.b)
q.f=!0}q.cO(new A.cv(new A.aM(o,p,n).gdg()))
q.cX()}}finally{s.m()}},
$S:2}
A.f5.prototype={
$1(a){var s,r=this.a,q=r.b
if(q===r)A.w(new A.bc("Local '"+r.a+"' has not been initialized."))
r=A.cI(a,a.$ti.c)
s=A.lD(r)
q.bF(this.b.bl({rawKind:"notifyUpdates",rawSql:this.c,rawParameters:s.a,typeInfo:s.b}))},
$S:84}
A.c5.prototype={
cu(){var s=this.b
if(s!=null){this.b=null
s.p()}}}
A.bW.prototype={
gj(a){return this.b},
n(a,b){if(b>=this.b)throw A.c(A.lg(b,this))
return this.a[b]},
q(a,b,c){var s
if(b>=this.b)throw A.c(A.lg(b,this))
s=this.a
s.$flags&2&&A.E(s)
s[b]=c},
sj(a,b){var s,r,q,p,o=this,n=o.b
if(b<n)for(s=o.a,r=s.$flags|0,q=b;q<n;++q){r&2&&A.E(s)
s[q]=0}else{n=o.a.length
if(b>n){if(n===0)p=new Uint8Array(b)
else p=o.eh(b)
B.d.R(p,0,o.b,o.a)
o.a=p}}o.b=b},
eh(a){var s=this.a.length*2
if(a!=null&&s<a)s=a
else if(s<8)s=8
return new Uint8Array(s)},
E(a,b,c,d,e){var s=this.b
if(c>s)throw A.c(A.a9(c,0,s,null,null))
B.d.E(this.a,b,c,d,e)},
R(a,b,c,d){return this.E(0,b,c,d,0)}}
A.eI.prototype={}
A.as.prototype={}
A.kr.prototype={}
A.c9.prototype={
I(a,b,c,d){return A.a1(this.a,this.b,a,!1,this.$ti.c)},
b5(a,b,c){return this.I(a,null,b,c)}}
A.d8.prototype={
p(){var s=this,r=A.he(null,t.H)
if(s.b==null)return r
s.c9()
s.d=s.b=null
return r},
dD(a){var s,r=this
if(r.b==null)throw A.c(A.x("Subscription has been canceled."))
r.c9()
s=A.m3(new A.j3(a),t.m)
s=s==null?null:A.aw(s)
r.d=s
r.c7()},
bF(a){if(this.b==null)return;++this.a
this.c9()},
bE(){return this.bF(null)},
aI(){var s=this
if(s.b==null||s.a<=0)return;--s.a
s.c7()},
c7(){var s=this,r=s.d
if(r!=null&&s.a<=0)s.b.addEventListener(s.c,r,!1)},
c9(){var s=this.d
if(s!=null)this.b.removeEventListener(this.c,s,!1)},
$iaf:1}
A.j2.prototype={
$1(a){return this.a.$1(a)},
$S:1}
A.j3.prototype={
$1(a){return this.a.$1(a)},
$S:1};(function aliases(){var s=J.aQ.prototype
s.e0=s.i
s=A.aa.prototype
s.e1=s.aq
s.e2=s.aO
s=A.q.prototype
s.cJ=s.E})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_1,q=hunkHelpers._static_0,p=hunkHelpers._instance_2u,o=hunkHelpers.installInstanceTearOff,n=hunkHelpers._instance_0u,m=hunkHelpers._instance_1u
s(J,"oP","nm",85)
r(A,"pm","nU",7)
r(A,"pn","nV",7)
r(A,"po","nW",7)
r(A,"pp","p2",86)
q(A,"m6","pg",0)
r(A,"pq","p3",9)
s(A,"pr","p5",10)
q(A,"m5","p4",0)
p(A.j.prototype,"gcU","ed",10)
o(A.bt.prototype,"gf4",0,1,null,["$2","$1"],["dd","f5"],43,0,0)
var l
n(l=A.c7.prototype,"gc2","aw",0)
n(l,"gc3","az",0)
n(l=A.aa.prototype,"ghs","aI",0)
n(l,"gc2","aw",0)
n(l,"gc3","az",0)
m(l=A.bu.prototype,"geE","eF",20)
p(l,"geI","eJ",10)
n(l,"geG","eH",0)
n(l=A.ca.prototype,"gc2","aw",0)
n(l,"gc3","az",0)
m(l,"geq","er",20)
p(l,"gew","ex",34)
n(l,"geu","ev",0)
m(l=A.dS.prototype,"ghi","hj",4)
p(l,"ghg","hh",81)
o(l,"ghX",0,5,null,["$5"],["hY"],28,0,0)
o(l,"ghK",0,3,null,["$3"],["hL"],30,0,0)
o(l,"ghC",0,4,null,["$4"],["hD"],22,0,0)
o(l,"ghT",0,4,null,["$4"],["hU"],22,0,0)
o(l,"ghZ",0,3,null,["$3"],["i_"],32,0,0)
p(l,"gi3","i4",23)
p(l,"ghI","hJ",23)
m(l,"ghG","hH",14)
o(l,"gi0",0,4,null,["$4"],["i1"],24,0,0)
o(l,"gib",0,4,null,["$4"],["ic"],24,0,0)
p(l,"gi7","i8",36)
p(l,"gi5","i6",6)
p(l,"ghP","hQ",6)
p(l,"ghR","hS",6)
p(l,"ghV","hW",6)
p(l,"gi9","ia",6)
p(l,"ghE","hF",6)
m(l,"gbK","hM",14)
o(l,"ghN",0,3,null,["$3"],["hO"],38,0,0)
m(l,"gbM","i2",14)
m(l,"gfv","fw",7)
m(l,"gfn","fo",39)
o(l,"gft",0,5,null,["$5"],["fu"],40,0,0)
o(l,"gfq",0,4,null,["$4"],["fs"],41,0,0)
o(l,"gfD",0,4,null,["$4"],["fE"],15,0,0)
o(l,"gfH",0,4,null,["$4"],["fI"],15,0,0)
o(l,"gfF",0,4,null,["$4"],["fG"],15,0,0)
p(l,"gfJ","fK",19)
p(l,"gfB","fC",19)
o(l,"gfz",0,5,null,["$5"],["fA"],44,0,0)
p(l,"gfl","fm",45)
p(l,"gfj","fk",46)
o(l,"gfh",0,3,null,["$3"],["fi"],47,0,0)
n(l=A.aO.prototype,"gbj","m",5)
n(l,"gfR","dw",5)
n(A.bS.prototype,"gbj","m",0)
n(A.dT.prototype,"gez","eA",0)
m(A.aM.prototype,"gdg","dh",67)
m(A.c2.prototype,"gh1","h2",1)
n(A.bv.prototype,"gf6","f7",0)
q(A,"pV","nZ",57)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.k,null)
q(A.k,[A.kv,J.z,A.cT,J.dF,A.u,A.dM,A.F,A.b7,A.hK,A.bL,A.ec,A.d2,A.et,A.dY,A.cA,A.dk,A.i5,A.hz,A.cy,A.dp,A.cJ,A.hq,A.eb,A.bK,A.ea,A.iF,A.eS,A.ak,A.eF,A.jO,A.jM,A.d3,A.I,A.db,A.c3,A.au,A.j,A.ey,A.N,A.bt,A.eR,A.ez,A.aa,A.eC,A.j0,A.dj,A.bu,A.jV,A.jU,A.aW,A.c0,A.iv,A.bR,A.jx,A.cc,A.eJ,A.V,A.q,A.eK,A.dO,A.dQ,A.jS,A.cf,A.eE,A.dV,A.dX,A.j1,A.el,A.cW,A.j4,A.h8,A.ai,A.y,A.eQ,A.cX,A.dZ,A.hy,A.ju,A.jv,A.al,A.aS,A.bT,A.fN,A.aZ,A.hO,A.b8,A.R,A.dJ,A.dL,A.hl,A.cv,A.aV,A.cU,A.ik,A.ie,A.im,A.il,A.bl,A.bm,A.dS,A.bp,A.ig,A.f6,A.dc,A.j5,A.eL,A.eH,A.jz,A.i9,A.cu,A.hJ,A.dN,A.fM,A.dR,A.bn,A.e_,A.hh,A.az,A.dT,A.cK,A.b9,A.hB,A.cS,A.dr,A.c4,A.dU,A.iq,A.dx,A.eB,A.j_,A.bv,A.c5,A.kr,A.d8])
q(J.z,[J.e7,J.cD,J.G,J.a_,J.ba,J.cE,J.aP])
q(J.G,[J.aQ,J.o,A.bN,A.cN])
q(J.aQ,[J.em,J.bk,J.a6])
r(J.e6,A.cT)
r(J.hn,J.o)
q(J.cE,[J.cC,J.e8])
q(A.u,[A.aX,A.n,A.be,A.d1,A.aD,A.bd])
q(A.aX,[A.b6,A.dy])
r(A.d7,A.b6)
r(A.d4,A.dy)
r(A.ay,A.d4)
q(A.F,[A.bc,A.aE,A.e9,A.ex,A.eq,A.eD,A.cQ,A.dG,A.ah,A.cZ,A.ew,A.ar,A.dP])
q(A.b7,[A.fa,A.fb,A.hW,A.ka,A.kc,A.iA,A.iz,A.jW,A.hf,A.ha,A.j9,A.j8,A.jk,A.hT,A.hS,A.iy,A.ht,A.hb,A.kh,A.ki,A.hP,A.fW,A.jJ,A.kg,A.kj,A.kk,A.f1,A.iY,A.iZ,A.fe,A.ff,A.fj,A.fk,A.fl,A.h7,A.f9,A.f7,A.jn,A.jr,A.js,A.hk,A.hi,A.jm,A.hN,A.ia,A.ib,A.ic,A.id,A.hG,A.hH,A.hF,A.hE,A.hD,A.io,A.fZ,A.hv,A.h5,A.k4,A.fc,A.fd,A.fg,A.fh,A.fi,A.jZ,A.iK,A.iI,A.iO,A.iR,A.iG,A.jF,A.jG,A.jE,A.jC,A.i3,A.hY,A.hZ,A.i_,A.i4,A.i2,A.f3,A.f5,A.j2,A.j3])
q(A.fa,[A.kf,A.iB,A.iC,A.jN,A.jb,A.jg,A.jf,A.jd,A.jc,A.jj,A.ji,A.jh,A.hU,A.hR,A.jI,A.jH,A.iE,A.iD,A.jA,A.jy,A.jY,A.ix,A.iw,A.k1,A.jR,A.jQ,A.fX,A.fY,A.fU,A.fT,A.fV,A.fP,A.fO,A.fQ,A.fR,A.fS,A.jK,A.jL,A.kl,A.fx,A.ft,A.fC,A.fE,A.fH,A.fw,A.fv,A.fF,A.fL,A.fJ,A.fI,A.fB,A.fA,A.fD,A.fK,A.fu,A.fy,A.fz,A.fG,A.fr,A.fq,A.fs,A.fp,A.fo,A.fn,A.f_,A.f0,A.ih,A.f8,A.jo,A.jp,A.jq,A.j6,A.hj,A.h_,A.h0,A.hx,A.hw,A.iT,A.iX,A.iU,A.iW,A.iH,A.iN,A.iQ,A.iJ,A.iP,A.iS,A.iL,A.iM,A.h3,A.h2,A.h1,A.ir,A.is,A.jD,A.i0,A.i1,A.hX,A.f4])
q(A.n,[A.ac,A.cx,A.aA,A.cF])
q(A.ac,[A.cY,A.aC,A.cH])
r(A.cw,A.be)
r(A.bH,A.aD)
r(A.eM,A.dk)
q(A.eM,[A.T,A.dl,A.dm,A.cd,A.eN])
r(A.cP,A.aE)
q(A.hW,[A.hQ,A.cs])
r(A.bb,A.cJ)
q(A.fb,[A.hp,A.kb,A.jX,A.k2,A.hg,A.h9,A.ja,A.jl,A.hu,A.hd,A.hc,A.jt,A.ip,A.iV,A.it])
r(A.bM,A.bN)
q(A.cN,[A.cL,A.bO])
q(A.bO,[A.df,A.dh])
r(A.dg,A.df)
r(A.cM,A.dg)
r(A.di,A.dh)
r(A.a8,A.di)
q(A.cM,[A.ee,A.ef])
q(A.a8,[A.eg,A.eh,A.ei,A.ej,A.ek,A.cO,A.bg])
r(A.ds,A.eD)
q(A.c3,[A.at,A.D])
q(A.bt,[A.c1,A.ce])
q(A.N,[A.dq,A.aH,A.d9,A.cr,A.c9])
r(A.c6,A.dq)
q(A.aa,[A.c7,A.ca])
q(A.eC,[A.aY,A.d5])
r(A.de,A.c1)
r(A.br,A.d9)
r(A.dn,A.bR)
r(A.dd,A.dn)
r(A.h4,A.dO)
r(A.i7,A.h4)
r(A.i8,A.dQ)
q(A.ah,[A.bP,A.cB])
q(A.j1,[A.cV,A.hA,A.bI,A.ed,A.aN,A.am,A.cz,A.aT,A.aL])
q(A.aS,[A.ev,A.bU,A.eu])
r(A.bV,A.b8)
r(A.dK,A.R)
q(A.dK,[A.e2,A.aO,A.bS])
q(A.dJ,[A.eG,A.eP])
q(A.V,[A.bo,A.S])
q(A.q,[A.bZ,A.aM,A.bW])
r(A.bY,A.hO)
q(A.S,[A.da,A.d6,A.c8,A.cg])
r(A.hC,A.hJ)
r(A.fm,A.dR)
r(A.b3,A.cS)
r(A.c2,A.hC)
q(A.dx,[A.eA,A.eO])
r(A.f2,A.fM)
r(A.dI,A.bn)
r(A.eI,A.bW)
r(A.as,A.eI)
s(A.dy,A.q)
s(A.df,A.q)
s(A.dg,A.cA)
s(A.dh,A.q)
s(A.di,A.cA)
s(A.c1,A.ez)
s(A.ce,A.eR)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{a:"int",H:"double",me:"num",C:"String",P:"bool",y:"Null",p:"List",k:"Object",hs:"Map",l:"JSObject"},mangledNames:{},types:["~()","~(l)","y()","a()","~(a)","v<~>()","a(a0,a)","~(~())","y(l)","~(@)","~(k,K)","v<~>(dc)","~(~)","y(k,K)","a(a0)","~(ep,a,a,a)","l()","~(bv)","y(@)","~(ep,a)","~(k?)","@()","a(R,a,a,a)","a(R,a)","a(a0,a,a,a_)","v<af<~>>()","~(al)","v<bn>()","a0?(R,a,a,a,a)","@(C)","a(R,a,a)","@(@)","a(R?,a,a)","y(@,K)","~(@,K)","~(k?,k?)","a(a0,a_)","~(a,@)","a(a0,a,a)","a(a())","~(~(a,C,a),a,a,a,a_)","a(a(aS),a,a,a)","y(a6,a6)","~(k[K?])","a(ep,a,a,a,a)","a(a(a),a)","a(kA,a)","a(kA,a,a)","bU()","k?(~)","k(k,K)","l(o<k?>)","C(k?)","v<y>()","~(a,C,a)","l(l?)","~(b5)","c5()","v<~>(a)","bj()","v<l>(C)","~(l5)","y(az)","v<y>(l)","l(k)","y(k?,K)","C?(k?)","~(b8)","l(l)","v<0^>(0^())<k?>","v<l>()","y(~())","P(C)","v<af<al>>()","@(@,C)","P()","P(c4)","~(aW,c0,aW,~())","v<b9>()","0&(k?,K)","~(bf<l>)","~(a_,a)","~(bf<aR<C>>)","y(~)","~(aR<C>)","a(@,@)","P(k?)","v<~>(a,bj)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof A.T&&a.b(c.a)&&b.b(c.b),"2;basicSupport,supportsReadWriteUnsafe":(a,b)=>c=>c instanceof A.dl&&a.b(c.a)&&b.b(c.b),"2;controller,sync":(a,b)=>c=>c instanceof A.dm&&a.b(c.a)&&b.b(c.b),"2;file,outFlags":(a,b)=>c=>c instanceof A.cd&&a.b(c.a)&&b.b(c.b),"2;result,resultCode":(a,b)=>c=>c instanceof A.eN&&a.b(c.a)&&b.b(c.b)}}
A.oi(v.typeUniverse,JSON.parse('{"a6":"aQ","em":"aQ","bk":"aQ","q4":"bN","a_":{"z":[]},"o":{"p":["1"],"G":[],"n":["1"],"z":[],"l":[]},"e7":{"z":[],"P":[],"A":[]},"cD":{"z":[],"y":[],"A":[]},"G":{"z":[],"l":[]},"aQ":{"G":[],"z":[],"l":[]},"ba":{"z":[]},"e6":{"cT":[]},"hn":{"o":["1"],"p":["1"],"G":[],"n":["1"],"z":[],"l":[]},"cE":{"H":[],"z":[]},"cC":{"H":[],"a":[],"z":[],"A":[]},"e8":{"H":[],"z":[],"A":[]},"aP":{"C":[],"z":[],"A":[]},"aX":{"u":["2"]},"b6":{"aX":["1","2"],"u":["2"],"u.E":"2"},"d7":{"b6":["1","2"],"aX":["1","2"],"n":["2"],"u":["2"],"u.E":"2"},"d4":{"q":["2"],"p":["2"],"aX":["1","2"],"n":["2"],"u":["2"]},"ay":{"d4":["1","2"],"q":["2"],"p":["2"],"aX":["1","2"],"n":["2"],"u":["2"],"q.E":"2","u.E":"2"},"bc":{"F":[]},"n":{"u":["1"]},"ac":{"n":["1"],"u":["1"]},"cY":{"ac":["1"],"n":["1"],"u":["1"],"ac.E":"1","u.E":"1"},"be":{"u":["2"],"u.E":"2"},"cw":{"be":["1","2"],"n":["2"],"u":["2"],"u.E":"2"},"aC":{"ac":["2"],"n":["2"],"u":["2"],"ac.E":"2","u.E":"2"},"d1":{"u":["1"],"u.E":"1"},"aD":{"u":["1"],"u.E":"1"},"bH":{"aD":["1"],"n":["1"],"u":["1"],"u.E":"1"},"cx":{"n":["1"],"u":["1"],"u.E":"1"},"cP":{"aE":[],"F":[]},"e9":{"F":[]},"ex":{"F":[]},"dp":{"K":[]},"eq":{"F":[]},"bb":{"cJ":["1","2"],"hs":["1","2"]},"aA":{"n":["1"],"u":["1"],"u.E":"1"},"cF":{"n":["ai<1,2>"],"u":["ai<1,2>"],"u.E":"ai<1,2>"},"bM":{"G":[],"z":[],"l":[],"b5":[],"A":[]},"bN":{"G":[],"z":[],"l":[],"b5":[],"A":[]},"cN":{"G":[],"z":[],"l":[]},"eS":{"b5":[]},"cL":{"G":[],"z":[],"l":[],"A":[]},"bO":{"a7":["1"],"G":[],"z":[],"l":[]},"cM":{"q":["H"],"p":["H"],"a7":["H"],"G":[],"n":["H"],"z":[],"l":[]},"a8":{"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[]},"ee":{"q":["H"],"p":["H"],"a7":["H"],"G":[],"n":["H"],"z":[],"l":[],"A":[],"q.E":"H"},"ef":{"q":["H"],"p":["H"],"a7":["H"],"G":[],"n":["H"],"z":[],"l":[],"A":[],"q.E":"H"},"eg":{"a8":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"eh":{"a8":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"ei":{"a8":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"ej":{"a8":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"ek":{"a8":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"cO":{"a8":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"bg":{"a8":[],"bj":[],"q":["a"],"p":["a"],"a7":["a"],"G":[],"n":["a"],"z":[],"l":[],"A":[],"q.E":"a"},"eD":{"F":[]},"ds":{"aE":[],"F":[]},"I":{"F":[]},"d3":{"ct":["1"]},"cQ":{"F":[]},"c3":{"ct":["1"]},"at":{"c3":["1"],"ct":["1"]},"D":{"c3":["1"],"ct":["1"]},"j":{"v":["1"]},"c1":{"bt":["1"]},"ce":{"bt":["1"]},"c6":{"dq":["1"],"N":["1"],"N.T":"1"},"c7":{"aa":["1"],"af":["1"],"aa.T":"1"},"aa":{"af":["1"],"aa.T":"1"},"dq":{"N":["1"]},"aH":{"N":["1"],"N.T":"1"},"de":{"c1":["1"],"bt":["1"],"bf":["1"]},"d9":{"N":["2"]},"ca":{"aa":["2"],"af":["2"],"aa.T":"2"},"br":{"d9":["1","2"],"N":["2"],"N.T":"2"},"dd":{"bR":["1"],"aR":["1"],"n":["1"]},"bd":{"u":["1"],"u.E":"1"},"q":{"p":["1"],"n":["1"]},"cJ":{"hs":["1","2"]},"cH":{"ac":["1"],"n":["1"],"u":["1"],"ac.E":"1","u.E":"1"},"bR":{"aR":["1"],"n":["1"]},"dn":{"bR":["1"],"aR":["1"],"n":["1"]},"p":{"n":["1"]},"aR":{"n":["1"]},"dG":{"F":[]},"aE":{"F":[]},"ah":{"F":[]},"bP":{"F":[]},"cB":{"F":[]},"cZ":{"F":[]},"ew":{"F":[]},"ar":{"F":[]},"dP":{"F":[]},"el":{"F":[]},"cW":{"F":[]},"eQ":{"K":[]},"bU":{"aS":[]},"ev":{"aS":[]},"eu":{"aS":[]},"bV":{"b8":[]},"e2":{"R":[]},"eG":{"d_":[],"a0":[]},"dK":{"R":[]},"dJ":{"d_":[],"a0":[]},"bo":{"V":["bo"],"V.E":"bo"},"bZ":{"q":["bm"],"p":["bm"],"n":["bm"],"q.E":"bm"},"cr":{"N":["1"],"N.T":"1"},"aO":{"R":[]},"S":{"V":["S"]},"eH":{"d_":[],"a0":[]},"da":{"S":[],"V":["S"],"V.E":"S"},"d6":{"S":[],"V":["S"],"V.E":"S"},"c8":{"S":[],"V":["S"],"V.E":"S"},"cg":{"S":[],"V":["S"],"V.E":"S"},"bS":{"R":[]},"eP":{"d_":[],"a0":[]},"aM":{"q":["k?"],"p":["k?"],"n":["k?"],"q.E":"k?"},"c2":{"l6":[]},"eA":{"dx":["l"]},"eO":{"dx":["l"]},"dI":{"bn":[]},"as":{"bW":["a"],"q":["a"],"p":["a"],"n":["a"],"q.E":"a"},"bW":{"q":["1"],"p":["1"],"n":["1"]},"eI":{"bW":["a"],"q":["a"],"p":["a"],"n":["a"]},"c9":{"N":["1"],"N.T":"1"},"d8":{"af":["1"]},"ni":{"p":["a"],"n":["a"]},"bj":{"p":["a"],"n":["a"]},"nP":{"p":["a"],"n":["a"]},"ng":{"p":["a"],"n":["a"]},"nN":{"p":["a"],"n":["a"]},"nh":{"p":["a"],"n":["a"]},"nO":{"p":["a"],"n":["a"]},"nb":{"p":["H"],"n":["H"]},"nc":{"p":["H"],"n":["H"]}}'))
A.oh(v.typeUniverse,JSON.parse('{"d2":1,"et":1,"dY":1,"cA":1,"dy":2,"eb":1,"bK":1,"bO":1,"cQ":2,"eR":1,"ez":1,"eC":1,"aY":1,"dj":1,"bu":1,"dn":1,"dO":2,"dQ":2,"dZ":1,"ed":1,"mQ":1}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",n:"Tried to operate on a released prepared statement",g:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=A.ax
return{b9:s("mQ<k?>"),cO:s("cr<o<k?>>"),dI:s("b5"),fM:s("l5"),fg:s("l6"),eT:s("b8"),d:s("b9"),dn:s("ct<l>"),eX:s("dU"),Q:s("n<@>"),C:s("F"),gk:s("e_"),b8:s("q1"),em:s("v<l>"),aQ:s("v<y>"),U:s("v<az?>"),bU:s("v<bY?>"),bd:s("aO"),gd:s("z"),M:s("o<v<~>>"),W:s("o<l>"),f:s("o<k>"),fS:s("o<+controller,sync(bf<al>,P)>"),e:s("o<+controller,sync(bf<~>,P)>"),gQ:s("o<+(aT,C)>"),bb:s("o<bV>"),db:s("o<af<@>>"),x:s("o<af<~>>"),s:s("o<C>"),bj:s("o<c2>"),bZ:s("o<c4>"),f6:s("o<eL>"),ey:s("o<bv>"),t:s("o<H>"),gn:s("o<@>"),gz:s("o<I?>"),c:s("o<k?>"),T:s("cD"),m:s("l"),V:s("a_"),g:s("a6"),aU:s("a7<@>"),aX:s("G"),bN:s("bd<bo>"),au:s("bd<S>"),q:s("p<l>"),r:s("p<C>"),j:s("p<@>"),g6:s("hs<C,a>"),a:s("bM"),eB:s("a8"),Z:s("bg"),P:s("y"),K:s("k"),gT:s("q6"),bQ:s("+()"),eJ:s("+(l,cu)"),ab:s("+(aT,C)"),f9:s("+(P,l)"),eN:s("+basicSupport,supportsReadWriteUnsafe(P,P)"),cf:s("+(l?,l)"),v:s("bS"),l:s("K"),aY:s("af<al>"),w:s("af<~>"),N:s("C"),dm:s("A"),eK:s("aE"),fQ:s("as"),p:s("bj"),ak:s("bk"),fL:s("R"),b:s("d_"),n:s("bY"),u:s("bn"),bS:s("at<a>"),h:s("at<~>"),bD:s("c5"),O:s("bp<l>"),Y:s("c9<l>"),cp:s("j<az>"),_:s("j<l>"),gp:s("j<0&>"),k:s("j<P>"),eI:s("j<@>"),B:s("j<a>"),D:s("j<~>"),c3:s("aH<l>"),aT:s("aH<aR<C>>"),fs:s("aZ<al,~()>"),fK:s("aZ<~,P()>"),bq:s("aZ<~,~()>"),eP:s("D<az>"),G:s("D<l>"),fa:s("D<P>"),F:s("D<~>"),y:s("P"),i:s("H"),z:s("@"),E:s("@(k)"),R:s("@(k,K)"),S:s("a"),eH:s("v<y>?"),J:s("az?"),A:s("l?"),X:s("k?"),dk:s("C?"),fN:s("as?"),ex:s("bY?"),a6:s("P?"),cD:s("H?"),I:s("a?"),cg:s("me?"),o:s("me"),H:s("~"),L:s("~()"),d5:s("~(k)"),da:s("~(k,K)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.a1=J.z.prototype
B.b=J.o.prototype
B.a=J.cC.prototype
B.h=J.aP.prototype
B.a2=J.a6.prototype
B.a3=J.G.prototype
B.aa=A.cL.prototype
B.d=A.bg.prototype
B.F=J.em.prototype
B.v=J.bk.prototype
B.j=new A.b3("Operation was cancelled")
B.J=new A.dY()
B.w=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.K=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.P=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.L=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.O=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.N=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.M=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.x=function(hooks) { return hooks; }

B.Q=new A.el()
B.f=new A.hK()
B.y=new A.i7()
B.e=new A.i8()
B.k=new A.j0()
B.R=new A.ju()
B.i=new A.eQ()
B.l=new A.aN("x",1,"opfsExternalLocks")
B.z=new A.aN("y",2,"opfsExternalLocksWorkaround")
B.A=new A.bI("/database",0,"database")
B.B=new A.bI("/database-journal",1,"journal")
B.n=new A.am(0,"unknown")
B.o=new A.am(1,"integer")
B.p=new A.am(2,"bigInt")
B.q=new A.am(3,"float")
B.r=new A.am(4,"text")
B.t=new A.am(5,"blob")
B.u=new A.am(6,"$null")
B.I=new A.am(7,"boolean")
B.C=s([B.n,B.o,B.p,B.q,B.r,B.t,B.u,B.I],A.ax("o<am>"))
B.S=new A.aL(0,"ok")
B.T=new A.aL(1,"getAutoCommit")
B.U=new A.aL(2,"executeBatch")
B.V=new A.aL(3,"updateSubscriptionManagement")
B.W=new A.aL(4,"notifyUpdates")
B.a4=s([B.S,B.T,B.U,B.V,B.W],A.ax("o<aL>"))
B.a_=new A.cz(0,"database")
B.a0=new A.cz(1,"journal")
B.D=s([B.a_,B.a0],A.ax("o<cz>"))
B.Z=new A.aN("s",0,"opfsShared")
B.X=new A.aN("i",3,"indexedDb")
B.Y=new A.aN("m",4,"inMemory")
B.a5=s([B.Z,B.l,B.z,B.X,B.Y],A.ax("o<aN>"))
B.E=s([],t.s)
B.a6=s([],t.c)
B.a7=s([B.A,B.B],A.ax("o<bI>"))
B.G=new A.aT(0,"opfs")
B.H=new A.aT(1,"indexedDb")
B.ae=new A.aT(2,"inMemory")
B.a8=s([B.G,B.H,B.ae],A.ax("o<aT>"))
B.a9=new A.ed(11,"simpleSuccessResponse")
B.au=new A.hA(2,"readWriteCreate")
B.m=new A.dl(!1,!1)
B.ab=new A.cV(0,"insert")
B.ac=new A.cV(1,"update")
B.ad=new A.cV(2,"delete")
B.af=A.ao("b5")
B.ag=A.ao("pY")
B.ah=A.ao("nb")
B.ai=A.ao("nc")
B.aj=A.ao("ng")
B.ak=A.ao("nh")
B.al=A.ao("ni")
B.am=A.ao("k")
B.an=A.ao("nN")
B.ao=A.ao("nO")
B.ap=A.ao("nP")
B.aq=A.ao("bj")
B.ar=new A.aV(14)
B.as=new A.aV(522)
B.at=new A.aV(778)
B.c=new A.aW(null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)})();(function staticFields(){$.jw=null
$.bA=A.t([],t.f)
$.p6=null
$.lo=null
$.l2=null
$.l1=null
$.mb=null
$.m4=null
$.mh=null
$.k6=null
$.kd=null
$.kT=null
$.jB=A.t([],A.ax("o<p<k>?>"))
$.ch=null
$.dA=null
$.dB=null
$.kM=!1
$.m=B.c})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal,r=hunkHelpers.lazy
s($,"q_","mm",()=>A.k7("_$dart_dartClosure"))
s($,"pZ","bG",()=>A.k7("_$dart_dartClosure_dartJSInterop"))
s($,"qv","mI",()=>B.c.aW(B.c,new A.kf(),A.ax("v<~>")))
s($,"qs","mG",()=>A.t([new J.e6()],A.ax("o<cT>")))
s($,"q8","mp",()=>A.aF(A.i6({
toString:function(){return"$receiver$"}})))
s($,"q9","mq",()=>A.aF(A.i6({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"qa","mr",()=>A.aF(A.i6(null)))
s($,"qb","ms",()=>A.aF(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(q){return q.message}}()))
s($,"qe","mv",()=>A.aF(A.i6(void 0)))
s($,"qf","mw",()=>A.aF(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(q){return q.message}}()))
s($,"qd","mu",()=>A.aF(A.lE(null)))
s($,"qc","mt",()=>A.aF(function(){try{null.$method$}catch(q){return q.message}}()))
s($,"qh","my",()=>A.aF(A.lE(void 0)))
s($,"qg","mx",()=>A.aF(function(){try{(void 0).$method$}catch(q){return q.message}}()))
s($,"qj","kX",()=>A.nT())
s($,"q3","cn",()=>$.mI())
s($,"q2","mn",()=>A.o_(!1,B.c,t.y))
s($,"qr","mF",()=>A.nS())
s($,"qn","mC",()=>A.nz(4096))
s($,"ql","mA",()=>new A.jR().$0())
s($,"qm","mB",()=>new A.jQ().$0())
s($,"qk","mz",()=>typeof FinalizationRegistry=="function"?FinalizationRegistry:null)
s($,"qo","ko",()=>A.mf(B.am))
s($,"qp","mD",()=>Symbol("jsBoxedDartObjectProperty"))
s($,"q5","mo",()=>{var q=new A.jv(new DataView(new ArrayBuffer(A.oD(8))))
q.e7()
return q})
s($,"pX","eY",()=>$.mo())
s($,"qt","mH",()=>A.nv(A.t([A.kB("files"),A.kB("blocks")],t.s)))
s($,"q0","kn",()=>{var q,p,o=A.aB(t.N,A.ax("bI"))
for(q=0;q<2;++q){p=B.a7[q]
o.q(0,p.c,p)}return o})
s($,"qq","mE",()=>B.R)
r($,"qi","dE",()=>{var q="navigator"
return A.nn(A.no(A.k9(A.mi(),q),A.kB("locks")))?A.k9(A.k9(A.mi(),q),"locks"):null})})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({SharedArrayBuffer:A.bN,ArrayBuffer:A.bM,ArrayBufferView:A.cN,DataView:A.cL,Float32Array:A.ee,Float64Array:A.ef,Int16Array:A.eg,Int32Array:A.eh,Int8Array:A.ei,Uint16Array:A.ej,Uint32Array:A.ek,Uint8ClampedArray:A.cO,CanvasPixelArray:A.cO,Uint8Array:A.bg})
hunkHelpers.setOrUpdateLeafTags({SharedArrayBuffer:true,ArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.bO.$nativeSuperclassTag="ArrayBufferView"
A.df.$nativeSuperclassTag="ArrayBufferView"
A.dg.$nativeSuperclassTag="ArrayBufferView"
A.cM.$nativeSuperclassTag="ArrayBufferView"
A.dh.$nativeSuperclassTag="ArrayBufferView"
A.di.$nativeSuperclassTag="ArrayBufferView"
A.a8.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$0=function(){return this()}
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$3$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$1$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$2$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$3$6=function(a,b,c,d,e,f){return this(a,b,c,d,e,f)}
Function.prototype.$2$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$1$1=function(a){return this(a)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.pK
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()