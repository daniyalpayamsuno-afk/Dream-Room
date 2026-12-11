#include "DreamEngine.h"
#include "FactoryPresets.h"
#include <iostream>
#include <cstdlib>
void check(bool b,const char* s){if(!b){std::cerr<<"FAIL "<<s<<'\n';std::exit(1);}std::cout<<"PASS "<<s<<'\n';}
int main(){check(sizeof(factoryPresets)/sizeof(factoryPresets[0])==50,"50 factory presets"); for(auto& preset:factoryPresets)for(size_t i=0;i<dream::Count;i++)if(preset.values[i]<dream::specs[i].lo||preset.values[i]>dream::specs[i].hi){std::cerr<<preset.name<<" invalid parameter\n";return 1;}check(true,"all preset parameter ranges");for(double sr:{44100.,48000.,96000.,192000.}){dream::Engine e;e.prepare(sr);auto p=dream::defaults();p[dream::Mix]=0;p[dream::Output]=0;e.set(p);e.snap();float l=.3f,r=-.2f;e.process(l,r);check(std::abs(l-.3f)<1e-6&&std::abs(r+.2f)<1e-6,"dry unity");p[dream::Mix]=100;p[dream::Decay]=4.2f;e.set(p);e.reset();double early=0,late=0;bool finite=true;for(int n=0;n<int(sr*9);n++){l=n==0?1:0;r=l;e.process(l,r);finite&=std::isfinite(l)&&std::isfinite(r)&&std::abs(l)<4&&std::abs(r)<4;if(n<sr*2)early+=l*l+r*r;if(n>sr*7)late+=l*l+r*r;}check(finite,"bounded impulse");check(early>.001&&late<early*.05,"reverb tail decays");p[dream::Bypass]=1;e.set(p);e.snap();l=.25f;r=-.5f;e.process(l,r);check(std::abs(l-.25f)<1e-6&&std::abs(r+.5f)<1e-6,"bypass unity");p[dream::Bypass]=0;p[dream::Decay]=20;p[dream::Size]=100;p[dream::Drift]=100;p[dream::Chorus]=100;p[dream::Depth]=100;p[dream::Mix]=100;e.set(p);e.reset();finite=true;for(int n=0;n<int(sr*3);n++){l=.3f*std::sin(float(n)*.021f);r=l;e.process(l,r);finite&=std::isfinite(l)&&std::isfinite(r)&&std::abs(l)<4&&std::abs(r)<4;}check(finite,"extreme settings stable");}
 dream::Engine e;e.prepare(48000);auto p=dream::defaults();
 p[dream::Mix]=100;p[dream::Chorus]=0;p[dream::Drift]=0;p[dream::Depth]=0;p[dream::Pre]=250;p[dream::Decay]=1;p[dream::Output]=0;p[dream::Width]=0;
 e.set(p);e.snap();float l=0,r=0;e.process(l,r);
 double before=0,after=0;bool finite2=true;
 for(int n=0;n<48000;n++){l=n==0?1.f:0.f;r=l;e.process(l,r);finite2&=std::isfinite(l)&&std::isfinite(r);if(n<9600)before+=std::abs(l)+std::abs(r);if(n>14400&&n<43200)after+=std::abs(l)+std::abs(r);}
 check(finite2,"pre-delay output finite");check(before<1e-4,"pre-delay holds back onset");check(after>before*10.f,"pre-delay releases wet tail");
 p[dream::Pre]=0;p[dream::Mix]=100;p[dream::Width]=0;p[dream::Output]=0;p[dream::Tone]=0;p[dream::Low]=20;p[dream::High]=20000;
 e.set(p);e.snap();e.reset();l=.4f;r=-.3f;for(int n=0;n<256;n++){l=.4f;r=-.3f;e.process(l,r);}
 check(std::abs(l-r)<1e-4,"width zero collapses to mono");
 p[dream::Width]=100;p[dream::Mix]=100;p[dream::Output]=0;e.set(p);e.snap();e.reset();
 bool silent=true;for(int n=0;n<48000;n++){l=0;r=0;e.process(l,r);silent&=std::isfinite(l)&&std::isfinite(r)&&std::abs(l)<1e-4f&&std::abs(r)<1e-4f;}
 check(silent,"silence stays silent");
 check(std::abs(e.modulation())<=1.0001f,"modulation bounded");}
