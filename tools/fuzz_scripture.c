/* JesusSaves v1.1.3: deterministic mutation fuzzer for the scripture parser (run under ASan/UBSan in CI) */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "desktop/scripture.h"
static void one(const char *t,size_t n){
 scripture_ref r; char b[640],o[640],l[96];
 if(scripture_parse(t,n,&r)){ char *u=scripture_url(&r); if(!u)abort(); free(u); scripture_text(&r,b,sizeof b); scripture_text(&r,b,8); scripture_label(&r,l,sizeof l);
   if(r.vstart<0||(r.vstart&&r.vend<r.vstart)) abort(); }
 if(scripture_find(t,n,&r)){ scripture_text(&r,b,32); }
 scripture_preview(t,t,o,sizeof o); scripture_preview(NULL,t,o,17); scripture_preview("x",t,o,1);}
int main(int argc,char**argv){
 const char *seeds[]={"John 3:16","1 Cor 13:4-7","Ps 23","Jude 3","see John 3:16-17 now","Song of Solomon 2:1","2nd John 5","First Timothy 3:16","https://x/passage/?search=John%203%3A16&version=NKJV","Rev 22:21\xE2\x80\x93" "21"};
 const char alpha[]="0123456789:- .,()abcdefghijklmnopqrstuvwxyzJPSR%\xE2\x80\x93";
 srand(12345); char b[200];
 for(long it=0; it<(argc>1?atol(argv[1]):300000); it++){
  const char *s=seeds[rand()%10]; size_t n=strlen(s); memcpy(b,s,n+1);
  int m=rand()%6; while(m--){ int k=rand()%4; size_t p=n?rand()%n:0;
   if(k==0&&n) b[p]=alpha[rand()%(sizeof alpha-1)];
   else if(k==1&&n<190){memmove(b+p+1,b+p,n-p+1); b[p]=alpha[rand()%(sizeof alpha-1)]; n++;}
   else if(k==2&&n>0){memmove(b+p,b+p+1,n-p); n--;}
   else if(k==3&&n>0){ b[p]=(char)rand(); } }
  b[n]=0; one(b,n);
 }
 puts("fuzz ok"); return 0;}
