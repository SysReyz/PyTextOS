#!/bin/bash
set -e
cd ~
BUILD=9230.1415
apk add micropython syslinux 2>/dev/null || true
rm -rf ~/myos/rootfs ~/myos/iso
mkdir -p ~/myos/rootfs/C/System/proc ~/myos/rootfs/C/System/sys ~/myos/rootfs/C/System/dev ~/myos/rootfs/C/System/tmp ~/myos/rootfs/C/System/lib ~/myos/rootfs/C/System/Installer ~/myos/rootfs/C/System/Legacy ~/myos/rootfs/C/System/cmd ~/myos/rootfs/C/System/acc ~/myos/rootfs/C/System/boot/grub/i386-pc ~/myos/rootfs/C/System/include ~/myos/rootfs/C/Apps /mnt/c/sysrey
printf '# startup\n' > ~/myos/rootfs/C/startup.cmd
printf 'mpy /C/System/Legacy/PYV552.PY\n' > ~/myos/rootfs/C/System/Legacy/legacy.cmd
printf 'mode=blue\n' > ~/myos/rootfs/C/System/edit.ini
printf 'PyTextOS 1.0 build %s\n' "$BUILD" > ~/myos/rootfs/C/System/VERSION.TXT
printf 'Type HELP in PyTextOS for commands.\n' > ~/myos/rootfs/C/System/HELP.TXT
cp /etc/mke2fs.conf ~/myos/rootfs/C/System/mke2fs.conf 2>/dev/null || printf '[defaults]\n' > ~/myos/rootfs/C/System/mke2fs.conf
for f in README.TXT LICENSE.TXT SETUP.INI DRIVERS.TXT POSTINST.CMD BOOT.TXT; do printf 'PyTextOS %s build %s\n' "$f" "$BUILD" > ~/myos/rootfs/C/System/Installer/$f; done
if [ -f /mnt/c/sysrey/PYV552.PY ]; then
  sed -e 's/chrome/echoer/g' -e 's/Chrome/Echoer/g' -e 's/MarioPaintComposer/PaintComposer/g' -e 's/Mario Paint Composer/Paint Composer/g' -e 's/mario_paint_composer/paint_composer/g' /mnt/c/sysrey/PYV552.PY > ~/myos/rootfs/C/System/Legacy/PYV552.PY
  echo "legacy 552 added, chrome renamed"
else echo "WARNING: PYV552.PY missing"; fi
cat > ~/myos/rootfs/C/System/Legacy/PyTxtOS_30line_RECONSTRUCTION.py << 'EOF_LEGACY'
# PyTxt OS 30 line RECONSTRUCTION, original lost after ~9 hours, recreated from RAM
username = input("Username: ")
if username == ("LucyDog"):
    password = input("Password: ")
    if password == ("DC.sxd1"):
        print("Welcome to PyTxt OS"); print("echoer"); print("files")
        PGM = input("> ")
        if PGM == ("echoer"):
            print("Welcome to echoer! Search anything. type ESC to leave")
            echoer = input("Search: ")
            if echoer == ("what is pytxt os?"):
                print("PyTxt OS is a text-based operating system written in Python.")
            elif echoer == ("esc"):
                print("Welcome to PyTxt OS"); print("echoer"); print("files")
    else: print("error")
else: print("error")
EOF_LEGACY
cat > ~/myos/rootfs/C/System/include/sge.h << 'EOF_SGE'
#ifndef SGE_H
#define SGE_H
/* Simple Graphics Extension (SGE) API for PyTextOS, build 9230.1415
   Robust framebuffer graphics. All drawing is clipped, never writes
   outside the screen. Drawing goes to a back buffer, call
   sge_present() to show it. If no framebuffer, sge_init fails cleanly
   and every other call is a safe no-op.
   int sge_init(void) 0 ok, negative SGE_ERR_* on failure
   const char *sge_error(void) text for last error
   int sge_width(void) int sge_height(void) int sge_ready(void)
   void sge_pixel(x,y,r,g,b) void sge_rect(x,y,w,h,r,g,b)
   void sge_frame(x,y,w,h,r,g,b) void sge_line(x1,y1,x2,y2,r,g,b)
   void sge_circle(cx,cy,rad,r,g,b) void sge_clear(r,g,b)
   void sge_present(void) void sge_close(void) safe twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/ioctl.h>
#include <linux/fb.h>
#define SGE_OK 0
#define SGE_ERR_NO_FB -1
#define SGE_ERR_IOCTL -2
#define SGE_ERR_MMAP -3
#define SGE_ERR_NOMEM -4
#define SGE_ERR_BAD_MODE -5
static int sge_fd=-1,sge_w=0,sge_h=0,sge_bpp=0,sge_stride=0,sge_err=SGE_OK;
static unsigned char*sge_fb=NULL,*sge_back=NULL;static long sge_len=0;
static const char*sge_error(void){
 switch(sge_err){
  case SGE_OK:return "ok";
  case SGE_ERR_NO_FB:return "no framebuffer device";
  case SGE_ERR_IOCTL:return "framebuffer ioctl failed";
  case SGE_ERR_MMAP:return "framebuffer mmap failed";
  case SGE_ERR_NOMEM:return "out of memory for back buffer";
  case SGE_ERR_BAD_MODE:return "unsupported framebuffer mode";
  default:return "unknown SGE error";
 }
}
static int sge_ready(void){return sge_fb!=NULL&&sge_back!=NULL;}
static int sge_width(void){return sge_ready()?sge_w:0;}
static int sge_height(void){return sge_ready()?sge_h:0;}
static void sge_close(void){
 if(sge_back){free(sge_back);sge_back=NULL;}
 if(sge_fb){munmap(sge_fb,sge_len);sge_fb=NULL;}
 if(sge_fd>=0){close(sge_fd);sge_fd=-1;}
 sge_w=sge_h=sge_bpp=sge_stride=0;sge_len=0;
}
static int sge_init(void){
 if(sge_ready())return SGE_OK;
 sge_err=SGE_OK;
 const char*paths[]={"/C/System/dev/fb0","/dev/fb0",0};
 for(int i=0;paths[i];i++){sge_fd=open(paths[i],O_RDWR);if(sge_fd>=0)break;}
 if(sge_fd<0){sge_err=SGE_ERR_NO_FB;return sge_err;}
 struct fb_var_screeninfo v;struct fb_fix_screeninfo f;
 if(ioctl(sge_fd,FBIOGET_VSCREENINFO,&v)!=0||ioctl(sge_fd,FBIOGET_FSCREENINFO,&f)!=0){
  sge_err=SGE_ERR_IOCTL;sge_close();return sge_err;}
 if(v.xres==0||v.yres==0||(v.bits_per_pixel!=16&&v.bits_per_pixel!=24&&v.bits_per_pixel!=32)||f.line_length==0||f.smem_len==0){
  sge_err=SGE_ERR_BAD_MODE;sge_close();return sge_err;}
 sge_w=v.xres;sge_h=v.yres;sge_bpp=v.bits_per_pixel;sge_stride=f.line_length;sge_len=f.smem_len;
 sge_fb=mmap(NULL,sge_len,PROT_READ|PROT_WRITE,MAP_SHARED,sge_fd,0);
 if(sge_fb==MAP_FAILED){sge_fb=NULL;sge_err=SGE_ERR_MMAP;sge_close();return sge_err;}
 sge_back=malloc(sge_len);
 if(!sge_back){sge_err=SGE_ERR_NOMEM;sge_close();return sge_err;}
 memcpy(sge_back,sge_fb,sge_len);
 return SGE_OK;
}
static void sge_pixel(int x,int y,int r,int g,int b){
 if(!sge_ready()||x<0||y<0||x>=sge_w||y>=sge_h)return;
 if(r<0)r=0;if(r>255)r=255;if(g<0)g=0;if(g>255)g=255;if(b<0)b=0;if(b>255)b=255;
 long off=(long)y*sge_stride+(long)x*(sge_bpp/8);
 if(off<0||off+(sge_bpp/8)>sge_len)return;
 if(sge_bpp==32){sge_back[off]=b;sge_back[off+1]=g;sge_back[off+2]=r;sge_back[off+3]=255;}
 else if(sge_bpp==24){sge_back[off]=b;sge_back[off+1]=g;sge_back[off+2]=r;}
 else if(sge_bpp==16){unsigned short c=((r>>3)<<11)|((g>>2)<<5)|(b>>3);memcpy(sge_back+off,&c,2);}
}
static void sge_rect(int x,int y,int w,int h,int r,int g,int b){
 if(!sge_ready()||w<=0||h<=0)return;
 int x1=x<0?0:x,y1=y<0?0:y,x2=x+w>sge_w?sge_w:x+w,y2=y+h>sge_h?sge_h:y+h;
 for(int j=y1;j<y2;j++)for(int i=x1;i<x2;i++)sge_pixel(i,j,r,g,b);
}
static void sge_frame(int x,int y,int w,int h,int r,int g,int b){
 if(w<=0||h<=0)return;
 sge_rect(x,y,w,1,r,g,b);sge_rect(x,y+h-1,w,1,r,g,b);
 sge_rect(x,y,1,h,r,g,b);sge_rect(x+w-1,y,1,h,r,g,b);
}
static void sge_line(int x1,int y1,int x2,int y2,int r,int g,int b){
 if(!sge_ready())return;
 int dx=abs(x2-x1),sx=x1<x2?1:-1,dy=-abs(y2-y1),sy=y1<y2?1:-1,err=dx+dy,guard=0;
 while(guard++<100000){sge_pixel(x1,y1,r,g,b);if(x1==x2&&y1==y2)break;int e2=2*err;if(e2>=dy){err+=dy;x1+=sx;}if(e2<=dx){err+=dx;y1+=sy;}}
}
static void sge_circle(int cx,int cy,int rad,int r,int g,int b){
 if(!sge_ready()||rad<=0)return;
 for(int y=cy-rad;y<=cy+rad;y++)for(int x=cx-rad;x<=cx+rad;x++){
  int dx=x-cx,dy=y-cy;if(dx*dx+dy*dy<=rad*rad)sge_pixel(x,y,r,g,b);}
}
static void sge_clear(int r,int g,int b){sge_rect(0,0,sge_w,sge_h,r,g,b);}
static void sge_present(void){if(sge_ready())memcpy(sge_fb,sge_back,sge_len);}
#endif
EOF_SGE
cat > ~/myos/sgedemo.c << 'EOF_DEMO'
#include <stdio.h>
#include <unistd.h>
#include "sge.h"
int main(void){
 if(sge_init()!=0){
  printf("\033[2J\033[H  SGE demo (text fallback: %s)\n\n",sge_error());
  const char*cols[]={"\033[41m","\033[42m","\033[44m","\033[43m","\033[45m","\033[46m"};
  for(int row=0;row<6;row++){printf("  ");for(int i=0;i<6;i++)printf("%s        ",cols[i]);printf("\033[0m\n");}
  printf("\n  SGE OK. Header: /C/System/include/sge.h\n  Press ENTER...");getchar();return 0;
 }
 sge_clear(0,0,128);
 sge_rect(40,40,220,140,255,0,0);sge_rect(300,40,220,140,0,200,0);
 sge_rect(40,220,220,140,0,0,255);sge_rect(300,220,220,140,255,200,0);
 sge_circle(sge_width()/2,sge_height()/2,70,255,255,255);
 sge_frame(20,20,sge_width()-40,sge_height()-40,255,255,0);
 sge_line(0,0,sge_width()-1,sge_height()-1,255,255,255);
 sge_line(0,sge_height()-1,sge_width()-1,0,255,255,255);
 sge_present();sleep(3);sge_close();return 0;
}
EOF_DEMO
cat > ~/myos/pgmlauncher.c << 'EOF_PGM'
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>
int main(int argc,char**argv){
 if(argc<2){printf("pgmlauncher: usage pgmlauncher <program> [args]\n");return 1;}
 pid_t pid=fork();
 if(pid==0){execv(argv[1],&argv[1]);printf("pgmlauncher: cannot launch %s\n",argv[1]);_exit(1);}
 int st;waitpid(pid,&st,0);return WIFEXITED(st)?WEXITSTATUS(st):1;
}
EOF_PGM
cat > ~/myos/interpret.c << 'EOF_INT'
#include <stdio.h>
int main(int argc,char**argv){printf("PyTextOS cmd interpreter build 9230.1415\n");if(argc>1)printf("file: %s\n",argv[1]);return 0;}
EOF_INT
cat > ~/myos/edit.c << 'EOF_EDIT'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <ctype.h>
#include <termios.h>
char buf[65536];int len=0,cur=0,hl=0,dark=0,popup=0;char *fname;char *status="";
struct termios oldt;
void raw(int on){if(on){tcgetattr(0,&oldt);struct termios t=oldt;t.c_lflag&=~(ICANON|ECHO);t.c_iflag&=~(IXON|ICRNL);t.c_cc[VMIN]=1;t.c_cc[VTIME]=0;tcsetattr(0,TCSANOW,&t);}else tcsetattr(0,TCSANOW,&oldt);}
int kw(const char*s,int n){const char*k[]={"print","if","else","for","in","range","while","def","return","True","False","None",0};for(int i=0;k[i];i++)if((int)strlen(k[i])==n&&!strncmp(s,k[i],n))return 1;return 0;}
void draw(){const char*bg=dark?"\033[40;37m":"\033[44;37m";printf("%s\033[2J\033[H",bg);printf("  %s  %s  %s  %s\r\n",hl?"CMDEDIT":"EDITTXT",fname,status,dark?"[dark]":"[blue]");printf("  Ctrl+S Save   Ctrl+Q Quit   Ctrl+D Dark/Blue\r\n");printf("------------------------------------------------------------\r\n");int row=4,col=1;for(int i=0;i<len;){if(buf[i]=='\n'){printf("%s\r\n",bg);if(i<cur){row++;col=1;}i++;continue;}if(hl&&buf[i]=='#'){printf("\033[90m");while(i<len&&buf[i]!='\n'){putchar(buf[i]);if(i<cur){col++;if(col>80){col=1;row++;}}i++;}continue;}if(hl&&(buf[i]=='"'||buf[i]=='\'')){char q=buf[i];printf("\033[92m");do{putchar(buf[i]);if(i<cur){col++;if(col>80){col=1;row++;}}i++;}while(i<len&&buf[i-1]!=q&&buf[i]!='\n');continue;}if(hl&&(isalpha(buf[i])||buf[i]=='_')){int j=i;while(j<len&&(isalnum(buf[j])||buf[j]=='_'))j++;printf(kw(buf+i,j-i)?"\033[95m":"\033[97m");while(i<j){putchar(buf[i]);if(i<cur){col++;if(col>80){col=1;row++;}}i++;}continue;}printf(hl&&isdigit(buf[i])?"\033[93m":"\033[97m");putchar(buf[i]);if(i<cur){col++;if(col>80){col=1;row++;}}i++;}printf("%s\033[%d;%dH",bg,row,col);fflush(stdout);}
void save(){int fd=open(fname,O_WRONLY|O_CREAT|O_TRUNC,0644);if(fd>=0){write(fd,buf,len);close(fd);status="[SAVED!]";if(popup){printf("\033[10;20H\033[47;30m  Save File: %s saved! Press any key  \033[0m",fname);fflush(stdout);char c;read(0,&c,1);}}else status="[SAVE FAILED]";}
int main(int argc,char**argv){fname="/C/untitled.txt";FILE*sf=fopen("/C/System/edit.ini","r");if(sf){char l[64];fgets(l,64,sf);if(strstr(l,"dark"))dark=1;fclose(sf);}for(int i=1;i<argc;i++){if(!strcmp(argv[i],"--cmd"))hl=1;else if(!strcmp(argv[i],"--popup"))popup=1;else fname=argv[i];}int fd=open(fname,O_RDONLY);if(fd>=0){len=read(fd,buf,sizeof(buf)-1);if(len<0)len=0;close(fd);}cur=len;char lock[256];snprintf(lock,256,"/C/System/tmp/edit.lock");FILE*lf=fopen(lock,"w");if(lf){fprintf(lf,"%s\n",fname);fclose(lf);}raw(1);draw();while(1){unsigned char c;if(read(0,&c,1)!=1)continue;if(c==17||c==3)break;else if(c==19)save();else if(c==4){dark=!dark;FILE*f=fopen("/C/System/edit.ini","w");if(f){fprintf(f,"mode=%s\n",dark?"dark":"blue");fclose(f);}}else if(c==27){unsigned char s[2];if(read(0,&s[0],1)!=1)continue;if(s[0]!='[')continue;if(read(0,&s[1],1)!=1)continue;if(s[1]=='D'&&cur>0)cur--;else if(s[1]=='C'&&cur<len)cur++;else if(s[1]=='A'){int col=0;while(cur-col>0&&buf[cur-col-1]!='\n')col++;int p=cur-col-1;if(p>=0){int pc=0;while(p-pc>0&&buf[p-pc-1]!='\n')pc++;cur=p-pc+(col<pc?col:pc);}}else if(s[1]=='B'){int col=0;while(cur-col>0&&buf[cur-col-1]!='\n')col++;int p=cur;while(p<len&&buf[p]!='\n')p++;if(p<len){p++;int pc=0;while(p+pc<len&&buf[p+pc]!='\n')pc++;cur=p+(col<pc?col:pc);}}else if(s[1]=='3'){unsigned char t;read(0,&t,1);if(cur<len){memmove(buf+cur,buf+cur+1,len-cur-1);len--;status="* modified";}}}else if(c==127||c==8){if(cur>0){memmove(buf+cur-1,buf+cur,len-cur);len--;cur--;status="* modified";}}else if(c=='\r'||c=='\n'){if(len<65535){memmove(buf+cur+1,buf+cur,len-cur);buf[cur++]='\n';len++;status="* modified";}}else if(c>=32&&c<127){if(len<65535){memmove(buf+cur+1,buf+cur,len-cur);buf[cur++]=c;len++;status="* modified";}}draw();}raw(0);remove(lock);printf("\033[0m\033[2J\033[H");return 0;}
EOF_EDIT
cat > ~/myos/shell.c << 'EOF_SHELL'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <stdint.h>
#include <unistd.h>
#include <dirent.h>
#include <ctype.h>
#include <time.h>
#include <fcntl.h>
#include <termios.h>
#include <signal.h>
#include <sys/mount.h>
#include <sys/wait.h>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <sys/ioctl.h>
#include <sys/reboot.h>
#include <sys/prctl.h>
#include <linux/reboot.h>
#include <linux/fs.h>
#define BUILD "9230.1415"
char sysname[64]="PyTextOS",username[64]="user";int installed_flag=0;time_t boot_time;int in_cmd=0;
char ui_lines[7][128];int ui_pct=0;long long copy_total=0,copy_done=0;char bsod_detail[256]="";
int shell_exec(char*line);
void diskinfo(void);
void parent_dev(const char*dev,char*out);
struct Err{const char*code;const char*id;const char*cause;};
struct Err errors[]={
 {"0x00000000","FAILED_TO_START","PyTextOS failed to start. The system may be corrupted."},
 {"0x00000001","LOW_STORAGE_OUT","The drive ran out of storage space."},
 {"0x000000AA","LOW_RAM","The system is critically low on RAM."},
 {"0x0000FA11","OUT_OF_RAM","The system ran out of RAM."},
 {"0xFFFFFFFF","INIT_KILLED","The PyTextOS init process was killed."},
 {"0x00000002","DISK_NOT_FOUND","No storage drive was found."},
 {"0x00000003","INSTALL_FAILED","Installation could not finish."},
 {"0x00000004","FILESYSTEM_CORRUPT","The filesystem is corrupted or unreadable."},
 {"0x00000005","DRIVE_READ_ERROR","A drive could not be read."},
 {"0x00000006","DRIVE_WRITE_ERROR","A drive could not be written to."},
 {"0x00000007","FORMAT_FAILED","Formatting the drive failed."},
 {"0x00000008","COPY_FAILED","A system file could not be copied or verified."},
 {"0x00000009","ACCOUNT_CORRUPT","The account file is corrupted or missing."},
 {"0x0000000A","SHELL_CRASHED","The PyTextOS shell crashed."},
 {"0x0000000B","TASK_CRASHED","A task crashed and took the system with it."},
 {"0x0000000C","DISPLAY_FAILED","The display could not be started."},
 {"0x0000000D","KEYBOARD_FAILED","The keyboard could not be started."},
 {"0x0000000E","BOOT_DRIVE_LOST","The boot drive disappeared."},
 {"0x0000000F","SYSTEM_FILE_MISSING","A required system file is missing."},
 {"0x00000010","SYSTEM_FILE_CORRUPT","A required system file is corrupted."},
 {"0x00000011","MEMORY_CORRUPT","Memory was corrupted."},
 {"0x00000012","STACK_OVERFLOW","A program used too much stack memory."},
 {"0x00000013","DIVIDE_BY_ZERO","A program divided by zero."},
 {"0x00000014","BAD_INSTRUCTION","The CPU was given a bad instruction."},
 {"0x00000015","HARDWARE_FAILED","A piece of hardware stopped responding."},
 {"0x00000016","OVERHEAT","The system overheated."},
 {"0x00000017","POWER_LOST","Power was lost unexpectedly."},
 {"0x00000018","CLOCK_FAILED","The system clock could not be read."},
 {"0x00000019","SCRIPT_CRASHED","A .CMD script crashed the system."},
 {"0x0000001A","LEGACY_CRASHED","Legacy mode crashed the system."},
 {"0x0000001B","UNKNOWN_ERROR","An unknown error crashed the system."},
 {0,0,0}};
void bsod(const char*id){
 struct Err*e=&errors[30];
 for(int i=0;errors[i].id;i++)if(!strcasecmp(errors[i].id,id))e=&errors[i];
 printf("\033[?25l\033[44;37m\033[2J\033[H");
 printf("\n\n  OH NO!\n");
 printf("  An error has occured that crashed the entire system.\n\n");
 printf("  Cause:\n  %s\n",e->cause);
 if(bsod_detail[0])printf("  %s\n",bsod_detail);
 printf("\n  Error Level %s\n",e->code);
 printf("  Error ID    %s\n\n",e->id);
 printf("  Press ESC to restart\n");
 printf("  Hold SHIFT+ESC to shut down system\n");
 fflush(stdout);sync();
 struct termios o,t;tcgetattr(0,&o);t=o;t.c_lflag&=~(ICANON|ECHO);t.c_cc[VMIN]=1;t.c_cc[VTIME]=0;tcsetattr(0,TCSANOW,&t);
 while(1){unsigned char c;if(read(0,&c,1)!=1)continue;
  if(c==27){
   struct termios p=t;p.c_cc[VMIN]=0;p.c_cc[VTIME]=2;tcsetattr(0,TCSANOW,&p);
   unsigned char x=0;int r=read(0,&x,1);
   tcsetattr(0,TCSANOW,&o);
   if(r==1&&(x=='S'||x=='s'||x==27))reboot(LINUX_REBOOT_CMD_POWER_OFF);
   reboot(LINUX_REBOOT_CMD_RESTART);
  }
 }
}
void ui_draw(void){
 struct winsize ws;int rows=25;if(ioctl(1,TIOCGWINSZ,&ws)==0&&ws.ws_row>0)rows=ws.ws_row;
 printf("\033[?25l");
 for(int i=0;i<7;i++)printf("\033[%d;1H\033[K  %s",6+i,ui_lines[i]);
 char mid[16];snprintf(mid,16,"%d%%",ui_pct);int filled=ui_pct*50/100,m=(50-(int)strlen(mid))/2;
 printf("\033[14;1H\033[K  ");
 for(int i=0;i<50;i++){int inmid=i>=m&&i<m+(int)strlen(mid);
  printf(i<filled?"\033[43;30m%c":"\033[40;37m%c",inmid?mid[i-m]:' ');}
 printf("\033[44;37m\033[%d;1H",rows);fflush(stdout);
}
void ui_log(const char*msg){
 char clean[128];strncpy(clean,msg,127);clean[127]=0;
 char *hit;while((hit=strstr(clean,"/D/"))!=NULL)hit[1]='C';
 int L=strlen(clean);if(L>=2&&clean[L-2]=='/'&&clean[L-1]=='D')clean[L-1]='C';
 for(int i=0;i<6;i++)strncpy(ui_lines[i],ui_lines[i+1],127);
 strncpy(ui_lines[6],clean,127);ui_lines[6][127]=0;ui_draw();
}
long long tree_size(const char*p){
 struct stat st;if(stat(p,&st)!=0)return 0;
 if(!S_ISDIR(st.st_mode))return st.st_size;
 long long total=0;DIR*d=opendir(p);if(!d)return 0;struct dirent*e;
 while((e=readdir(d))){if(!strcmp(e->d_name,".")||!strcmp(e->d_name,".."))continue;
  char c[512];snprintf(c,512,"%s/%s",p,e->d_name);total+=tree_size(c);}
 closedir(d);return total;
}
static const uint32_t K256[64]={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2};
#define RR(x,n)(((x)>>(n))|((x)<<(32-(n))))
void sha256_hex(const char*msg,char out[65]){
 uint32_t h[8]={0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19};
 size_t len=strlen(msg);size_t total=((len+9+63)/64)*64;unsigned char*buf=calloc(total,1);
 if(!buf)bsod("OUT_OF_RAM");
 memcpy(buf,msg,len);buf[len]=0x80;uint64_t bits=len*8;
 for(int i=0;i<8;i++)buf[total-1-i]=(bits>>(i*8))&0xff;
 for(size_t off=0;off<total;off+=64){uint32_t w[64];
  for(int i=0;i<16;i++)w[i]=(buf[off+i*4]<<24)|(buf[off+i*4+1]<<16)|(buf[off+i*4+2]<<8)|buf[off+i*4+3];
  for(int i=16;i<64;i++){uint32_t s0=RR(w[i-15],7)^RR(w[i-15],18)^(w[i-15]>>3);uint32_t s1=RR(w[i-2],17)^RR(w[i-2],19)^(w[i-2]>>10);w[i]=w[i-16]+s0+w[i-7]+s1;}
  uint32_t a=h[0],b=h[1],c=h[2],d=h[3],e=h[4],f=h[5],g=h[6],hh=h[7];
  for(int i=0;i<64;i++){uint32_t S1=RR(e,6)^RR(e,11)^RR(e,25);uint32_t ch=(e&f)^(~e&g);uint32_t t1=hh+S1+ch+K256[i]+w[i];uint32_t S0=RR(a,2)^RR(a,13)^RR(a,22);uint32_t mj=(a&b)^(a&c)^(b&c);uint32_t t2=S0+mj;hh=g;g=f;f=e;e=d+t1;d=c;c=b;b=a;a=t1+t2;}
  h[0]+=a;h[1]+=b;h[2]+=c;h[3]+=d;h[4]+=e;h[5]+=f;h[6]+=g;h[7]+=hh;}
 free(buf);for(int i=0;i<8;i++)sprintf(out+i*8,"%08x",h[i]);out[64]=0;
}
void trim(char*s){int n=strlen(s);while(n&&isspace((unsigned char)s[n-1]))s[--n]=0;while(isspace((unsigned char)*s))memmove(s,s+1,strlen(s));}
void logmsg(const char*file,const char*msg){
 if(!installed_flag)return;char p[128];snprintf(p,128,"/C/System/%s",file);
 FILE*f=fopen(p,"a");if(!f)return;long e=time(NULL)-boot_time;
 fprintf(f,"%02ld:%02ld:%02ld - %s\n",e/3600,(e/60)%60,e%60,msg);fclose(f);
}
void ulog(const char*verb,const char*what){char m[512];snprintf(m,512,"User %s %s",verb,what);logmsg("logs.txt",m);}
void slog(const char*msg){char m[512];snprintf(m,512,"System %s",msg);logmsg("syslogs.txt",m);}
int resolve_case(const char*in,char*out){
 if(access(in,F_OK)==0){strncpy(out,in,255);return 1;}
 char tmp[256];strncpy(tmp,in,255);tmp[255]=0;
 char cur[256]="";char *save=NULL;char *tok=strtok_r(tmp,"/",&save);
 if(in[0]=='/')strcpy(cur,"/");else{getcwd(cur,256);strcat(cur,"/");}
 while(tok){
  if(!strcmp(tok,".")){tok=strtok_r(NULL,"/",&save);continue;}
  if(!strcmp(tok,"..")){strcat(cur,"../");tok=strtok_r(NULL,"/",&save);continue;}
  DIR*d=opendir(cur[0]?cur:".");if(!d)return 0;struct dirent*e;int found=0;
  while((e=readdir(d))){if(!strcasecmp(e->d_name,tok)){strcat(cur,e->d_name);found=1;break;}}
  closedir(d);if(!found)return 0;
  tok=strtok_r(NULL,"/",&save);if(tok)strcat(cur,"/");
 }
 strncpy(out,cur,255);return 1;
}
void rpath(char*arg,char*out){if(!arg[0]){strcpy(out,".");return;}if(!resolve_case(arg,out))strncpy(out,arg,255);}
int is_system_path(const char*p){char r[256];rpath((char*)p,r);return !strncasecmp(r,"/C/System",9);}
int file_in_use(const char*p){FILE*f=fopen("/C/System/tmp/edit.lock","r");if(!f)return 0;char l[256];fgets(l,256,f);fclose(f);l[strcspn(l,"\n")]=0;return !strcasecmp(l,p);}
void catfile(const char*p){char r[256];rpath((char*)p,r);FILE*f=fopen(r,"r");if(!f){printf("(no %s)\n",p);return;}ulog("opened file",r);char b[512];size_t n;while((n=fread(b,1,511,f))>0){b[n]=0;printf("%s",b);}fclose(f);}
void fmt_size(long long bytes,char*out){
 if(bytes>=1024LL*1024*1024&&bytes%(1024LL*1024*1024)==0)sprintf(out,"%lldGB",bytes/(1024LL*1024*1024));
 else if(bytes>=1024*1024&&bytes%(1024*1024)==0)sprintf(out,"%lldMB",bytes/(1024*1024));
 else if(bytes>=1024&&bytes%1024==0)sprintf(out,"%lldKB",bytes/1024);
 else sprintf(out,"%lldB",bytes);
}
void lsdir(const char*p){
 char r[256];rpath((char*)p,r);
 char disp[256];
 if(!strcmp(r,"."))getcwd(disp,256);else strncpy(disp,r,255);
 DIR*d=opendir(r);if(!d){printf("(no %s)\n",p);return;}
 struct Ent{char name[128];char size[32];char date[64];int isdir;long long bytes;}ents[512];
 int n=0,ndir=0,nfile=0;long long total=0;int sizew=7;
 struct dirent*e;
 while((e=readdir(d))&&n<512){
  if(!strcmp(e->d_name,".")||!strcmp(e->d_name,".."))continue;
  if(!strcmp(e->d_name,"lost+found"))continue;
  if(strstr(r,"/System")&&(!strcmp(e->d_name,"proc")||!strcmp(e->d_name,"sys")||!strcmp(e->d_name,"dev")||!strcmp(e->d_name,"tmp")))continue;
  char full[512];snprintf(full,512,"%s/%s",r,e->d_name);
  struct stat st;if(stat(full,&st)!=0)continue;
  strncpy(ents[n].name,e->d_name,127);
  ents[n].isdir=S_ISDIR(st.st_mode);
  ents[n].bytes=ents[n].isdir?0:st.st_size;
  if(ents[n].isdir){strcpy(ents[n].size,"<DIR>");ndir++;}
  else{fmt_size(st.st_size,ents[n].size);nfile++;total+=st.st_size;}
  if((int)strlen(ents[n].size)>sizew)sizew=strlen(ents[n].size);
  struct tm*tm=localtime(&st.st_mtime);
  strftime(ents[n].date,64,"%B %d, %Y",tm);
  n++;
 }
 closedir(d);
 printf("Directory of %s%s:\n",disp,disp[strlen(disp)-1]=='/'?"":"/");
 for(int i=0;i<n;i++)
  printf("%-28.28s  %*s  %s\n",ents[i].name,sizew,ents[i].size,ents[i].date);
 char ts[32],fs[32];fmt_size(total,ts);
 struct statvfs v;long long freeb=0;
 if(statvfs(r,&v)==0)freeb=(long long)v.f_bavail*v.f_frsize;
 fmt_size(freeb,fs);
 printf("    Total DIR: %d      Total size %s\n",ndir,ts);
 printf("   Total FILE: %d      Total free %s\n",nfile,fs);
}
void launch(const char*prog,char*a1,char*a2){
 pid_t pid=fork();if(pid==0){
  if(a2)execl("/C/System/pgmlauncher","pgmlauncher",prog,a1,a2,NULL);
  else if(a1)execl("/C/System/pgmlauncher","pgmlauncher",prog,a1,NULL);
  else execl("/C/System/pgmlauncher","pgmlauncher",prog,NULL);
  execl(prog,prog,a1,a2,NULL);_exit(1);
 }waitpid(pid,NULL,0);
}
void run_edit(char*file,int cmd,int popup){char r[256];rpath(file,r);ulog("opened file",r);
 pid_t pid=fork();if(pid==0){
  if(cmd&&popup)execl("/C/System/edit","edit","--cmd","--popup",r,NULL);
  else if(cmd)execl("/C/System/edit","edit","--cmd",r,NULL);
  else if(popup)execl("/C/System/edit","edit","--popup",r,NULL);
  else execl("/C/System/edit","edit",r,NULL);_exit(1);}waitpid(pid,NULL,0);}
struct Var{char name[32];char val[256];}vars[64];int nvars=0;
char*getvar(const char*n){for(int i=0;i<nvars;i++)if(!strcmp(vars[i].name,n))return vars[i].val;char*e=getenv(n);return e?e:"";}
void setvar(const char*n,const char*v){setenv(n,v,1);for(int i=0;i<nvars;i++)if(!strcmp(vars[i].name,n)){strncpy(vars[i].val,v,255);return;}if(nvars<64){strncpy(vars[nvars].name,n,31);strncpy(vars[nvars].val,v,255);nvars++;}}
void eval_print(char*s){trim(s);if(s[0]=='(')s++;int n=strlen(s);if(n&&s[n-1]==')')s[n-1]=0;trim(s);char*plus=strchr(s,'+');if(plus&&s[0]!='"'){*plus=0;eval_print(s);eval_print(plus+1);return;}if(s[0]=='"'||s[0]=='\''){char q=s[0];s++;char*e=strchr(s,q);if(e)*e=0;printf("%s",s);}else if(isdigit((unsigned char)s[0])||s[0]=='-')printf("%s",s);else printf("%s",getvar(s));}
int eval_cond(char*s){char a[64],op[4],b[64];if(sscanf(s,"%63s %3s %63s",a,op,b)!=3)return 0;char*va=isdigit((unsigned char)a[0])?a:getvar(a);char*vb=(b[0]=='"'||isdigit((unsigned char)b[0]))?b:getvar(b);if(vb[0]=='"'){vb++;char*e=strchr(vb,'"');if(e)*e=0;}if(!strcmp(op,"=="))return !strcmp(va,vb);if(!strcmp(op,"!="))return strcmp(va,vb)!=0;if(!strcmp(op,">"))return atoi(va)>atoi(vb);if(!strcmp(op,"<"))return atoi(va)<atoi(vb);return 0;}
char lines[256][256];int nlines=0;
int indentof(char*s){int i=0;while(s[i]==' ')i++;return i;}
void run_cmd(const char*path);
int exec_range(int a,int b){for(int i=a;i<b;i++){char line[256];strncpy(line,lines[i],255);line[255]=0;int ind=indentof(line);char*s=line+ind;trim(s);if(!s[0]||s[0]=='#')continue;
 if(!strncasecmp(s,"mpy ",4)){char r[256];rpath(s+4,r);launch("/C/System/micropython",r,NULL);}
 else if(!strncmp(s,"print",5)){eval_print(s+5);printf("\n");}
 else if(!strncmp(s,"if ",3)){int j=i+1;while(j<b&&(!lines[j][0]||indentof(lines[j])>ind))j++;char cond[128];strncpy(cond,s+3,127);char*c=strchr(cond,':');if(c)*c=0;if(eval_cond(cond))if(exec_range(i+1,j)==2)return 2;i=j-1;}
 else if(!strncmp(s,"for ",4)){char var[32];int cnt=0;sscanf(s,"for %31s in range(%d)",var,&cnt);int j=i+1;while(j<b&&(!lines[j][0]||indentof(lines[j])>ind))j++;for(int k=0;k<cnt;k++){char v[32];snprintf(v,32,"%d",k);setvar(var,v);if(exec_range(i+1,j)==2)return 2;}i=j-1;}
 else if(strchr(s,'=')&&!strchr(s,' ')&&s[0]!='"'){char name[32],val[128];char*e=strchr(s,'=');*e=0;strncpy(name,s,31);trim(name);strncpy(val,e+1,127);trim(val);if(val[0]=='"'||val[0]=='\''){char q=val[0];char*st=val+1;char*en=strchr(st,q);if(en)*en=0;setvar(name,st);}else setvar(name,val);}
 else{char copy[256];strncpy(copy,s,255);copy[255]=0;if(shell_exec(copy)==2)return 2;}}return 0;}
void run_cmd(const char*path){char r[256];rpath((char*)path,r);FILE*f=fopen(r,"r");if(!f){printf("(no %s)\n",path);return;}ulog("ran script",r);
 char saved[256][256];int savedn=nlines;memcpy(saved,lines,sizeof(lines));
 nlines=0;while(nlines<256&&fgets(lines[nlines],256,f)){lines[nlines][strcspn(lines[nlines],"\n")]=0;nlines++;}fclose(f);
 in_cmd++;exec_range(0,nlines);in_cmd--;
 memcpy(lines,saved,sizeof(lines));nlines=savedn;}
int path_run(const char*cmd,char*arg){
 const char*dirs[]={"/C/System","/C/System/cmd","/C/System/Legacy","/C/Apps","/C",0};
 for(int di=0;dirs[di];di++){
  DIR*d=opendir(dirs[di]);if(!d)continue;struct dirent*e;
  while((e=readdir(d))){
   char base[128];strncpy(base,e->d_name,127);base[127]=0;
   char*dot=strrchr(base,'.');char ext[16]="";if(dot){strncpy(ext,dot,15);*dot=0;}
   if(strcasecmp(base,cmd)&&strcasecmp(e->d_name,cmd))continue;
   char full[512];snprintf(full,512,"%s/%s",dirs[di],e->d_name);closedir(d);
   if(!strcasecmp(ext,".cmd")){run_cmd(full);return 1;}
   if(!strcasecmp(ext,".py")){launch("/C/System/micropython",full,NULL);return 1;}
   struct stat st;stat(full,&st);
   if(S_ISREG(st.st_mode)&&(st.st_mode&0111)){launch(full,arg[0]?arg:NULL,NULL);return 1;}
   return 0;
  }closedir(d);
 }return 0;
}
int scan_drives(char names[][32],long long sizes[]){DIR*d=opendir("/C/System/sys/block");if(!d)return 0;struct dirent*e;int n=0;while((e=readdir(d))&&n<16){if(strncmp(e->d_name,"sd",2)&&strncmp(e->d_name,"vd",2)&&strncmp(e->d_name,"nvme",4)&&strncmp(e->d_name,"mmcblk",6))continue;if(strstr(e->d_name,"nvme")&&strchr(e->d_name,'p'))continue;if(strstr(e->d_name,"mmcblk")&&strchr(e->d_name,'p'))continue;strncpy(names[n],e->d_name,31);char p[256];snprintf(p,256,"/C/System/sys/block/%s/size",e->d_name);FILE*f=fopen(p,"r");long long sec=0;if(f){fscanf(f,"%lld",&sec);fclose(f);}sizes[n]=sec*512/1024/1024;n++;}closedir(d);return n;}
void sysinfo(){
 printf("System: %s build %s\n",sysname,BUILD);
 FILE*f=fopen("/C/System/proc/cpuinfo","r");char l[256];
 if(f){while(fgets(l,256,f))if(!strncmp(l,"model name",10)){printf("CPU:%s",strchr(l,':')+1);break;}fclose(f);}
 f=fopen("/C/System/proc/meminfo","r");
 if(f){while(fgets(l,256,f))if(!strncmp(l,"MemTotal",8)){
   long long kb=atoll(strchr(l,':')+1);long long mb=(kb+512)/1024;
   if(mb>=1024)printf("RAM: %lldGB\n",(mb+512)/1024);
   else printf("RAM: %lldMB\n",mb);
   break;}fclose(f);}
 char names[16][32];long long sizes[16];int n=scan_drives(names,sizes);
 printf("STORAGE:\n");
 for(int i=0;i<n;i++){
   if(sizes[i]>=1024)printf("  %c: %lldGB\n",'C'+i,(sizes[i]+512)/1024);
   else printf("  %c: %lldMB\n",'C'+i,sizes[i]);
 }
}
int valid_name(const char*s){int n=strlen(s);if(n<1||n>20)return 0;for(int i=0;i<n;i++)if(!isalnum((unsigned char)s[i])&&s[i]!='-'&&s[i]!='_')return 0;return 1;}
int verify_file(const char*a,const char*b){
 int fa=open(a,O_RDONLY),fb=open(b,O_RDONLY);if(fa<0||fb<0){if(fa>=0)close(fa);if(fb>=0)close(fb);return 0;}
 unsigned char ba[4096],bb[4096];ssize_t ra,rb;int ok=1;
 while(1){ra=read(fa,ba,4096);rb=read(fb,bb,4096);if(ra!=rb){ok=0;break;}if(ra==0)break;
  for(ssize_t i=0;i<ra;i++)if(ba[i]!=bb[i]){ok=0;break;}if(!ok)break;}
 close(fa);close(fb);return ok;
}
int copyfile(const char*a,const char*b){
 for(int attempt=0;attempt<2;attempt++){
  int in=open(a,O_RDONLY);if(in<0)return 0;
  int out=open(b,O_WRONLY|O_CREAT|O_TRUNC,0755);if(out<0){close(in);return 0;}
  unsigned char buf[4096];ssize_t r;
  while((r=read(in,buf,4096))>0){if(write(out,buf,r)!=r){close(in);close(out);return 0;}
   if(copy_total>0){copy_done+=r;int np=50+(int)(copy_done*50/copy_total);if(np>99)np=99;if(np!=ui_pct){ui_pct=np;ui_draw();}}
   usleep(1000);}
  close(in);fsync(out);close(out);
  if(verify_file(a,b))return 1;
 }
 return 0;
}
void copytree(const char*src,const char*dst){
 mkdir(dst,0755);DIR*d=opendir(src);if(!d)return;struct dirent*e;
 while((e=readdir(d))){if(!strcmp(e->d_name,".")||!strcmp(e->d_name,".."))continue;
  if(!strcmp(e->d_name,"proc")||!strcmp(e->d_name,"sys")||!strcmp(e->d_name,"dev")||!strcmp(e->d_name,"tmp")||!strcmp(e->d_name,"lost+found"))continue;
  char s[512],t[512];snprintf(s,512,"%s/%s",src,e->d_name);snprintf(t,512,"%s/%s",dst,e->d_name);
  struct stat st;stat(s,&st);if(S_ISDIR(st.st_mode))copytree(s,t);
  else if(copy_total>0){char m[256];snprintf(m,256,"Copying %s...",t);ui_log(m);int ok=copyfile(s,t);snprintf(m,256,"Copying %s... %s",t,ok?"verified":"FAILED");ui_log(m);}
  else copyfile(s,t);}
 closedir(d);
}
int is_pytextos_proc(const char*name,const char*exe,long long rss,int pid){
 if(rss<=0)return 0;
 if(!exe[0])return 0;
 if(strncmp(exe,"/C/",3))return 0;
 (void)name;(void)pid;return 1;
}
void tasklist(){
 printf("%-18s %5s  %4s  %-8s %s\n","NAME","PID","CPU","RAM","STORAGE");
 double up=1;FILE*uf=fopen("/C/System/proc/uptime","r");if(uf){fscanf(uf,"%lf",&up);fclose(uf);}
 DIR*d=opendir("/C/System/proc");if(!d)return;struct dirent*e;
 while((e=readdir(d))){if(!isdigit((unsigned char)e->d_name[0]))continue;
  int pid=atoi(e->d_name);
  char p[256],name[128]="?";snprintf(p,256,"/C/System/proc/%s/comm",e->d_name);
  FILE*f=fopen(p,"r");if(f){fgets(name,128,f);name[strcspn(name,"\n")]=0;fclose(f);}
  long long rss=0;snprintf(p,256,"/C/System/proc/%s/status",e->d_name);f=fopen(p,"r");
  if(f){char l[256];while(fgets(l,256,f))if(!strncmp(l,"VmRSS:",6)){rss=atoll(l+6)*1024;break;}fclose(f);}
  char exep[256],exe[256]="";snprintf(exep,256,"/C/System/proc/%s/exe",e->d_name);
  ssize_t el=readlink(exep,exe,255);if(el>0)exe[el]=0;
  if(!is_pytextos_proc(name,exe,rss,pid))continue;
  if(pid==1)strcpy(name,"PyTextOS");
  else if(!strcmp(name,"init"))strcpy(name,"shell");
  long long ticks=0;snprintf(p,256,"/C/System/proc/%s/stat",e->d_name);f=fopen(p,"r");
  if(f){char l[1024];fgets(l,1024,f);fclose(f);char*rp=strrchr(l,')');
   if(rp){char*tok=strtok(rp+2," ");for(int i=0;i<20&&tok;i++){if(i==11||i==12)ticks+=atoll(tok);tok=strtok(NULL," ");}}}
  double cpu=up>0?(ticks/100.0)/up*100:0;if(cpu>100)cpu=100;
  long long stor=0;struct stat st;if(stat(exe,&st)==0)stor=st.st_size;
  char ram[32],sto[32],cpus[16];fmt_size(rss,ram);fmt_size(stor,sto);snprintf(cpus,16,"%.0f%%",cpu);
  printf("%-18.18s %5s  %4s  %-8s %s\n",name,e->d_name,cpus,ram,sto);}
 closedir(d);
}
void mktask(char*arg){
 if(!arg[0]){printf("usage: MKTSK <FILE/PROCESS/SCRIPT>\n");return;}
 pid_t pid=fork();if(pid<0)bsod("OUT_OF_RAM");
 if(pid==0){
  char *base=strrchr(arg,'/');base=base?base+1:arg;
  char nm[16];strncpy(nm,base,15);nm[15]=0;prctl(PR_SET_NAME,nm,0,0,0);
  char r[256];rpath(arg,r);
  int L=strlen(r);
  if(L>4&&!strcasecmp(r+L-4,".cmd"))run_cmd(r);
  else if(L>3&&!strcasecmp(r+L-3,".py"))launch("/C/System/micropython",r,NULL);
  else if(access(r,X_OK)==0)launch(r,NULL,NULL);
  else{char copy[256];strncpy(copy,arg,255);shell_exec(copy);}
  fflush(stdout);_exit(0);
 }
 printf("MKTSK: started %s PID %d\n",arg,(int)pid);
}
void killtask(char*arg){
 if(!arg[0]){printf("usage: KILLTASK <PROCESS|PID>\n");return;}
 if(!strcasecmp(arg,"init")||!strcasecmp(arg,"PyTextOS")||!strcasecmp(arg,"shell")||atoi(arg)==1)bsod("INIT_KILLED");
 if(isdigit((unsigned char)arg[0])){
  int pid=atoi(arg);
  if(pid==(int)getpid())bsod("INIT_KILLED");
  if(kill(pid,SIGTERM)==0){usleep(100000);kill(pid,SIGKILL);printf("KILLTASK: killed PID %d\n",pid);}
  else printf("KILLTASK: no PID %d\n",pid);
  return;
 }
 DIR*d=opendir("/C/System/proc");if(!d)return;struct dirent*e;int killed=0;
 while((e=readdir(d))){if(!isdigit((unsigned char)e->d_name[0]))continue;
  int pid=atoi(e->d_name);if(pid<=1)continue;
  char p[256],name[128]="";snprintf(p,256,"/C/System/proc/%s/comm",e->d_name);
  FILE*f=fopen(p,"r");if(f){fgets(name,128,f);name[strcspn(name,"\n")]=0;fclose(f);}
  if(!strcasecmp(name,arg)){kill(pid,SIGTERM);usleep(100000);kill(pid,SIGKILL);printf("KILLTASK: killed %s PID %d\n",name,pid);killed++;}}
 closedir(d);if(!killed)printf("KILLTASK: no process %s\n",arg);
}
void pathmgr(char*arg){
 if(!arg[0]){printf("PATH=%s\n",getvar("PATH"));for(int i=0;i<nvars;i++)printf("%s=%s\n",vars[i].name,vars[i].val);return;}
 char *eq=strchr(arg,'=');if(eq){*eq=0;setvar(arg,eq+1);printf("%s=%s\n",arg,eq+1);}
 else printf("%s=%s\n",arg,getvar(arg));
}
void sysmnt(char*arg){
 if(!strcmp(arg,"--help")||!arg[0]){printf("SYSMNT - System Maintenance Utility\n  --fix-files  Repair broken/corrupted system files\n  --bak-data   Back up user data to /C/backup.vhd\n  --res-data <path>  Restore user data\n  --help       Show this help\n");return;}
 if(!strcmp(arg,"--fix-files")){
  mkdir("/C/System",0755);mkdir("/C/System/Installer",0755);mkdir("/C/System/Legacy",0755);
  mkdir("/C/System/cmd",0755);mkdir("/C/System/tmp",0755);mkdir("/C/System/acc",0755);mkdir("/C/Apps",0755);
  if(access("/C/startup.cmd",F_OK)!=0){FILE*f=fopen("/C/startup.cmd","w");fprintf(f,"# startup\n");fclose(f);}
  printf("SYSMNT: system files checked and repaired.\n");slog("repaired system files with SYSMNT.");return;}
 if(!strcmp(arg,"--bak-data")){
  mkdir("/C/backup.vhd",0755);DIR*d=opendir("/C");struct dirent*e;
  while(d&&(e=readdir(d))){if(!strcmp(e->d_name,".")||!strcmp(e->d_name,"..")||!strcasecmp(e->d_name,"System")||!strcasecmp(e->d_name,"backup.vhd")||!strcmp(e->d_name,"lost+found"))continue;
   char s[512],t[512];snprintf(s,512,"/C/%s",e->d_name);snprintf(t,512,"/C/backup.vhd/%s",e->d_name);
   struct stat st;stat(s,&st);if(S_ISDIR(st.st_mode))copytree(s,t);else copyfile(s,t);}
  if(d)closedir(d);
  printf("SYSMNT: backed up user data to /C/backup.vhd\n");slog("backed up user data.");return;}
 if(!strncmp(arg,"--res-data",10)){
  char *p=arg+10;trim(p);const char*src=p[0]?p:"/C/backup.vhd";
  DIR*d=opendir(src);struct dirent*e;
  while(d&&(e=readdir(d))){if(!strcmp(e->d_name,".")||!strcmp(e->d_name,".."))continue;
   char s[512],t[512];snprintf(s,512,"%s/%s",src,e->d_name);snprintf(t,512,"/C/%s",e->d_name);
   struct stat st;stat(s,&st);if(S_ISDIR(st.st_mode))copytree(s,t);else copyfile(s,t);}
  if(d)closedir(d);
  printf("SYSMNT: restored user data.\n");slog("restored user data.");return;}
 printf("SYSMNT: unknown flag %s\n",arg);
}
struct Help{const char*name;const char*desc;};
struct Help helps[]={
 {"help","Show this menu, or help <command>"},{"dir","List files in a folder"},
 {"cd","Change folder, cd.. goes up"},{"pwd","Show current folder"},
 {"mkdir","Create a folder (md)"},{"rmdir","Delete empty folder (rd)"},
 {"del","Delete a file"},{"copy","Copy file: copy src dst"},
 {"move","Move/rename file (ren)"},{"cat","Show file contents (type)"},
 {"edit","EDITTXT editor, Ctrl+S save Ctrl+Q quit"},{"mkcmd","Create and edit a .cmd script"},
 {"run","Run a .cmd script"},{"legacy","Run original PYV552.PY"},
 {"mpy","Run Python file with MicroPython"},{"mpy-cross","Compile .py to .mpy"},
 {"datetime","Show date and time"},{"whoami","Show system name and username"},
 {"sysinfo","CPU, RAM and storage info"},{"diskinfo","Show disks, partitions, letters, type"},
 {"sge","Simple Graphics Extension demo"},{"taskmgr","List PyTextOS processes"},
 {"tasklist","NAME PID CPU RAM STORAGE"},{"mktsk","Start file/process/script in background"},
 {"killtask","Kill process by name or PID"},{"errors","List error codes"},{"bsod","Test blue screen: bsod <ERROR_ID>"},
 {"pathmgr","View/set PATH and variables"},{"sysmnt","System maintenance, sysmnt --help"},
 {"calc","Calculator"},{"files","List drives"},{"tictactoe","Tic tac toe game"},
 {"echo","Print text"},{"ver","Show version and build"},{"clear","Clear screen (cls)"},
 {"restart","Restart system (reboot)"},{"exit","Shut down"},{0,0}};
void show_help(char*arg){
 if(arg[0]){for(int i=0;helps[i].name;i++)if(!strcasecmp(helps[i].name,arg)){printf("%s - %s\n",helps[i].name,helps[i].desc);return;}printf("No help for %s\n",arg);return;}
 struct winsize ws;int cols=80;
 if(ioctl(1,TIOCGWINSZ,&ws)==0&&ws.ws_col>40)cols=ws.ws_col;
 int half=cols/2;
 printf("PyTextOS %s build %s - Help\n\n",sysname,BUILD);
 const char*secs[3]={"FILES","SYSTEM","APPS & SCRIPTS"};
 const char*lists[3][16]={
  {"dir","cd","pwd","mkdir","rmdir","del","copy","move","cat","files","diskinfo",0},
  {"whoami","sysinfo","taskmgr","tasklist","mktsk","killtask","errors","pathmgr","sysmnt","datetime","ver","clear","restart","exit",0},
  {"edit","mkcmd","run","legacy","mpy","mpy-cross","sge","calc","tictactoe","echo","help",0}};
 for(int s=0;s<3;s++){
  printf("%s\n",secs[s]);
  int cnt=0;while(lists[s][cnt])cnt++;
  for(int i=0;i<cnt;i+=2){
   for(int k=0;k<2&&i+k<cnt;k++){
    char entry[128]="";
    for(int j=0;helps[j].name;j++)if(!strcmp(helps[j].name,lists[s][i+k]))
      snprintf(entry,128,"%-10s %s",helps[j].name,helps[j].desc);
    if(k==0)printf("  %-*.*s",half-2,half-2,entry);
    else printf("%s",entry);
   }
   printf("\n");
  }
  printf("\n");
 }
 printf("Programs in PATH folders also run by name. pathmgr shows PATH.\n");
}
void tui_box(const char*title){
 struct winsize ws;int cols=80,rows=25;
 if(ioctl(1,TIOCGWINSZ,&ws)==0&&ws.ws_col>0){cols=ws.ws_col;rows=ws.ws_row;}
 printf("\033[?25l\033[44;37m\033[2J\033[H");
 printf("\033[47;30m  PyTextOS 1.0 Setup Utility%*s\033[44;37m\r\n",cols-28,"");
 printf("\r\n  \033[33m%s\033[37m\r\n\r\n",title);
 printf("\033[%d;1H\033[47;30m PyTextOS 1.0 Setup | build %s | ENTER=Continue | Please wait...%*s\033[44;37m",rows,BUILD,cols-74>0?cols-74:0,"");
 printf("\033[5;1H");fflush(stdout);
}
void tui_progress(const char*msg,int pct){(void)msg;if(pct!=ui_pct){ui_pct=pct;ui_draw();}}
void wait_any_key(){struct termios o,t;tcgetattr(0,&o);t=o;t.c_lflag&=~(ICANON|ECHO);t.c_cc[VMIN]=1;t.c_cc[VTIME]=0;tcsetattr(0,TCSANOW,&t);char c;read(0,&c,1);tcsetattr(0,TCSANOW,&o);}
void eject_iso(){const char*d[]={"/C/System/dev/sr0","/C/System/dev/cdrom",0};for(int i=0;d[i];i++){int fd=open(d[i],O_RDONLY|O_NONBLOCK);if(fd>=0){ioctl(fd,0x5309,0);close(fd);}}}
struct Part{char dev[32];int drive;int part;long long mb;char status[16];};
void part_status(const char*dev,char*out){
 char path[128];snprintf(path,128,"/C/System/dev/%s",dev);int fd=open(path,O_RDONLY);
 if(fd<0){strcpy(out,"Unallocated");return;}unsigned char b[128];read(fd,b,128);
 if(!memcmp(b+3,"NTFS",4))strcpy(out,"NTFS");
 else if(!memcmp(b+54,"FAT16",5))strcpy(out,"FAT16");
 else if(!memcmp(b+82,"FAT32",5))strcpy(out,"FAT32");
 else if(!memcmp(b+3,"EXFAT",5))strcpy(out,"exFAT");
 else{unsigned char m[2];lseek(fd,1080,SEEK_SET);read(fd,m,2);strcpy(out,(m[0]==0x53&&m[1]==0xEF)?"ext4":"Unallocated");}
 close(fd);
}
int list_parts(struct Part*parts){
 char names[16][32];long long sizes[16];int nd=scan_drives(names,sizes);int n=0;
 for(int i=0;i<nd;i++){
  strncpy(parts[n].dev,names[i],31);parts[n].drive=i+1;parts[n].part=0;parts[n].mb=sizes[i];part_status(names[i],parts[n].status);n++;
  char dirp[256];snprintf(dirp,256,"/C/System/sys/block/%s",names[i]);DIR*d=opendir(dirp);if(!d)continue;struct dirent*e;
  while((e=readdir(d))&&n<32){
   if(strncmp(e->d_name,names[i],strlen(names[i])))continue;
   char suffix=e->d_name[strlen(names[i])];
   if(!isdigit((unsigned char)suffix)&&suffix!='p')continue;
   char sp[512];snprintf(sp,512,"%s/%s/size",dirp,e->d_name);FILE*f=fopen(sp,"r");long long sec=0;if(f){fscanf(f,"%lld",&sec);fclose(f);}
   strncpy(parts[n].dev,e->d_name,31);parts[n].drive=i+1;
   const char*num=e->d_name+strlen(names[i]);if(*num=='p')num++;parts[n].part=atoi(num);
   parts[n].mb=sec*512/1024/1024;part_status(e->d_name,parts[n].status);n++;
  }closedir(d);
 }return n;
}
void diskinfo(void){
 struct Part parts[32];int n=list_parts(parts);
 struct Part show[32];int ns=0;
 for(int i=0;i<n;i++){
  int haspart=0;
  for(int j=0;j<n;j++)if(parts[j].drive==parts[i].drive&&parts[j].part>0)haspart=1;
  if(parts[i].part==0&&haspart)continue;
  show[ns]=parts[i];if(show[ns].part==0)show[ns].part=1;ns++;
 }
 char letters[32];for(int i=0;i<32;i++)letters[i]=' ';
 struct stat rootst;dev_t rootdev=0;
 if(stat("/C",&rootst)==0)rootdev=rootst.st_dev;
 int installed=-1;
 for(int i=0;i<ns;i++){
  char path[128];snprintf(path,128,"/C/System/dev/%s",show[i].dev);
  struct stat st;if(stat(path,&st)==0&&rootdev&&st.st_rdev==rootdev)installed=i;
 }
 if(installed>=0)letters[installed]='C';
 char next='D';
 for(int i=0;i<ns;i++)if(i!=installed)letters[i]=next++;
 printf("%4s %-4s %3s %7s %-18s %6s %7s\n","DISK","PART","LTR","SIZE","TYPE","USED","FREE");
 for(int i=0;i<ns;i++){
  char base[32];parent_dev(show[i].dev,base);
  char type[32]="Internal HDD";
  char rp[256],link[512]="";
  snprintf(rp,256,"/C/System/sys/block/%s/device",base);
  ssize_t ll=readlink(rp,link,511);if(ll>0)link[ll]=0;
  int removable=0,rotational=1;
  snprintf(rp,256,"/C/System/sys/block/%s/removable",base);
  FILE*f=fopen(rp,"r");if(f){fscanf(f,"%d",&removable);fclose(f);}
  snprintf(rp,256,"/C/System/sys/block/%s/queue/rotational",base);
  f=fopen(rp,"r");if(f){fscanf(f,"%d",&rotational);fclose(f);}
  if(!strncmp(base,"nvme",4))strcpy(type,"Internal NVMe");
  else if(!strncmp(base,"mmcblk",6))strcpy(type,"External Storage");
  else if(strstr(link,"usb")||removable)strcpy(type,rotational?"External Storage":"USB Device");
  else if(!rotational)strcpy(type,"Internal SSD");
  else strcpy(type,"Internal HDD");
  char size[32],used[32]="-",free_[32]="-";
  if(show[i].mb>=1024)snprintf(size,32,"%lldGB",show[i].mb/1024);
  else snprintf(size,32,"%lldMB",show[i].mb);
  struct statvfs v;int have=0;
  if(i==installed&&statvfs("/C",&v)==0)have=1;
  else{
   char dev[128];snprintf(dev,128,"/C/System/dev/%s",show[i].dev);
   mkdir("/C/System/tmp/mnt",0755);umount("/C/System/tmp/mnt");
   const char*fs[]={"ext4","vfat","exfat","ntfs3",0};
   for(int k=0;fs[k];k++)if(mount(dev,"/C/System/tmp/mnt",fs[k],MS_RDONLY,NULL)==0){
    if(statvfs("/C/System/tmp/mnt",&v)==0)have=1;
    umount("/C/System/tmp/mnt");break;
   }
  }
  if(have){
   long long ub=(long long)(v.f_blocks-v.f_bfree)*v.f_frsize;
   long long fb=(long long)v.f_bavail*v.f_frsize;
   snprintf(used,32,"%lldMB",(ub+524288)/1048576);snprintf(free_,32,"%lldMB",(fb+524288)/1048576);
  }
  printf("%4d %-4d %3c %7s %-18s %6s %7s\n",show[i].drive,show[i].part,letters[i],size,type,used,free_);
 }
}
void mbr_create(const char*dev,long long mb){
 char path[128];snprintf(path,128,"/C/System/dev/%s",dev);int fd=open(path,O_RDWR);if(fd<0)return;
 unsigned char mbr[512];read(fd,mbr,512);int slot=-1;
 for(int i=0;i<4;i++)if(mbr[446+i*16+4]==0){slot=i;break;}if(slot<0){close(fd);return;}
 unsigned char*e=mbr+446+slot*16;memset(e,0,16);e[0]=0x80;e[4]=0x83;
 unsigned int start=2048,secs=mb*2048;memcpy(e+8,&start,4);memcpy(e+12,&secs,4);
 mbr[510]=0x55;mbr[511]=0xAA;lseek(fd,0,SEEK_SET);write(fd,mbr,512);fsync(fd);close(fd);
}
void mbr_delete(struct Part*pt){
 if(pt->part==0){char path[128];snprintf(path,128,"/C/System/dev/%s",pt->dev);int fd=open(path,O_RDWR);if(fd>=0){unsigned char z[512]={0};write(fd,z,512);fsync(fd);close(fd);}return;}
 char base[32];strncpy(base,pt->dev,31);int L=strlen(base);while(L&&isdigit((unsigned char)base[L-1]))base[--L]=0;if(L&&base[L-1]=='p')base[--L]=0;
 char path[128];snprintf(path,128,"/C/System/dev/%s",base);int fd=open(path,O_RDWR);if(fd<0)return;
 unsigned char mbr[512];read(fd,mbr,512);memset(mbr+446+(pt->part-1)*16,0,16);
 lseek(fd,0,SEEK_SET);write(fd,mbr,512);fsync(fd);close(fd);
}
int select_drive(char*outdev,long long*outmb){
 struct Part parts[32];int sel=0;
 while(1){
  int n=list_parts(parts);if(!n)return 0;if(sel>=n)sel=n-1;if(sel<0)sel=0;
  tui_box("Select drive");
  printf("  %5s %s %12s %15s\r\n","DRIVE","PART","SIZE","STATUS");
  for(int i=0;i<n;i++){if(i==sel)printf("\033[47;30m");char pc[2]={'-',0};if(parts[i].part)pc[0]='0'+parts[i].part;
   printf("  %5d %s %10lldMB %15s%*s\033[44;37m\r\n",parts[i].drive,pc,parts[i].mb,parts[i].status,20,"");}
  printf("\r\n  UP/DOWN Navigate   C Create partition   D Delete   ENTER Install here\r\n");fflush(stdout);
  struct termios o,t;tcgetattr(0,&o);t=o;t.c_lflag&=~(ICANON|ECHO);t.c_cc[VMIN]=1;t.c_cc[VTIME]=0;tcsetattr(0,TCSANOW,&t);
  unsigned char c;read(0,&c,1);
  if(c==27){unsigned char x[2];read(0,&x[0],1);read(0,&x[1],1);tcsetattr(0,TCSANOW,&o);if(x[1]=='A'&&sel>0)sel--;if(x[1]=='B'&&sel<n-1)sel++;continue;}
  tcsetattr(0,TCSANOW,&o);
  if(c=='\r'||c=='\n'){strncpy(outdev,parts[sel].dev,31);*outmb=parts[sel].mb;return 1;}
  if(c=='d'||c=='D')mbr_delete(&parts[sel]);
  if((c=='c'||c=='C')&&parts[sel].part==0){char l[64];printf("\033[?25h\r\n  Size: ");fflush(stdout);fgets(l,64,stdin);long long sz=atoll(l);printf("  Unit [M]B / [G]B: ");fflush(stdout);fgets(l,64,stdin);if(sz>0)mbr_create(parts[sel].dev,(l[0]=='g'||l[0]=='G')?sz*1024:sz);}
 }
}
void full_format(const char*dev,long long mb){
 int fd=open(dev,O_WRONLY);if(fd<0){snprintf(bsod_detail,256,"Could not open drive");bsod("DRIVE_WRITE_ERROR");}
 static unsigned char zero[1048576];
 long long total=mb;if(total<=0)total=256;
 ui_log("Full formatting drive...");
 for(long long i=0;i<total;i++){
  if(write(fd,zero,1048576)<1048576)break;
  int pct=(int)((i+1)*100/total);
  if(i%4==0||i==total-1)tui_progress("",pct/2);
 }
 fsync(fd);close(fd);sync();
 ui_log("Full formatting drive... done");
}
int is_partition_dev(const char*dev){
 if(!strncmp(dev,"nvme",4)||!strncmp(dev,"mmcblk",6))return strchr(dev,'p')!=NULL;
 int L=strlen(dev);return L>0&&isdigit((unsigned char)dev[L-1]);
}
void parent_dev(const char*dev,char*out){
 strncpy(out,dev,31);out[31]=0;
 if(!strncmp(dev,"nvme",4)||!strncmp(dev,"mmcblk",6)){char*p=strrchr(out,'p');if(p)*p=0;return;}
 int L=strlen(out);while(L&&isdigit((unsigned char)out[L-1]))out[--L]=0;
}
void partition1_dev(const char*dev,char*out){
 if(!strncmp(dev,"nvme",4)||!strncmp(dev,"mmcblk",6))snprintf(out,32,"%sp1",dev);
 else snprintf(out,32,"%s1",dev);
}
int write_bootloader(const char*selected){
 char parent[32],path[128];parent_dev(selected,parent);
 snprintf(path,128,"/C/System/dev/%s",parent);
 int fd=open(path,O_RDWR);if(fd<0)return 0;
 unsigned char mbr[512];if(read(fd,mbr,512)!=512){close(fd);return 0;}
 int bf=open("/C/System/boot/mbr.bin",O_RDONLY);if(bf<0){close(fd);return 0;}
 unsigned char boot[512];int br=read(bf,boot,512);close(bf);if(br<440){close(fd);return 0;}
 memcpy(mbr,boot,440);
 for(int i=0;i<4;i++)mbr[446+i*16]=0x00;
 mbr[446]=0x80;
 mbr[510]=0x55;mbr[511]=0xAA;
 lseek(fd,0,SEEK_SET);if(write(fd,mbr,512)!=512){close(fd);return 0;}
 fsync(fd);close(fd);sync();
 pid_t pid=fork();if(pid==0){
  freopen("/C/System/tmp/extlinux.log","w",stdout);
  freopen("/C/System/tmp/extlinux.log","a",stderr);
  mkdir("/proc",0755);mount("proc","/proc","proc",0,NULL);mkdir("/dev",0755);mount("devtmpfs","/dev","devtmpfs",0,NULL);execl("/C/System/extlinux","extlinux","--install","/D/System/boot",NULL);_exit(127);}
 int st;waitpid(pid,&st,0);
 if(!WIFEXITED(st)||WEXITSTATUS(st)!=0){
  FILE*lf=fopen("/C/System/tmp/extlinux.log","r");
  if(lf){char line[256];while(fgets(line,256,lf)){line[strcspn(line,"\n")]=0;if(line[0]){strncpy(bsod_detail,line,255);break;}}fclose(lf);}
  return 0;
 }
 sync();return 1;
}
void installer(){
 char drive[32];long long dsize=0;if(!select_drive(drive,&dsize))bsod("DISK_NOT_FOUND");
 char dev[128];snprintf(dev,128,"/C/System/dev/%s",drive);mkdir("/D",0755);umount("/D");int has=0;
 if(mount(dev,"/D","ext4",0,NULL)==0){if(access("/D/System/user.txt",F_OK)==0)has=1;umount("/D");}
 if(has){printf("\033[?25h\n  Existing install detected. Overwrite? (y/n): ");fflush(stdout);char l[64];fgets(l,64,stdin);if(l[0]!='y'&&l[0]!='Y')return;}
 tui_box("System name and user");char l[128];
 printf("\033[?25h  Enter a system name: ");fflush(stdout);fgets(l,128,stdin);l[strcspn(l,"\n")]=0;trim(l);if(l[0])strncpy(sysname,l,63);
 char user[64],pass[64];
 while(1){printf("  Enter a username: ");fflush(stdout);fgets(user,64,stdin);user[strcspn(user,"\n")]=0;trim(user);if(valid_name(user))break;printf("  Invalid A-Z a-z 0-9 - _ 1-20.\n");}
 while(1){printf("  Enter your memorable password: ");fflush(stdout);fgets(pass,64,stdin);pass[strcspn(pass,"\n")]=0;trim(pass);if(valid_name(pass))break;printf("  Invalid A-Z a-z 0-9 - _ 1-20.\n");}
 strncpy(username,user,63);
 memset(ui_lines,0,sizeof(ui_lines));ui_pct=0;copy_total=0;copy_done=0;
 tui_box("Formatting and copying");ui_draw();
 umount("/D");
 if(!is_partition_dev(drive)){
  ui_log("Creating partition 1...");
  int zfd=open(dev,O_RDWR);static unsigned char z[1048576];
  if(zfd>=0){write(zfd,z,1048576);fsync(zfd);close(zfd);}
  mbr_create(drive,dsize-2);
  int rfd=open(dev,O_RDWR);if(rfd>=0){ioctl(rfd,BLKRRPART,0);close(rfd);}
  sleep(1);
  char p1[32];partition1_dev(drive,p1);strncpy(drive,p1,31);
  snprintf(dev,128,"/C/System/dev/%s",drive);dsize-=2;
  ui_log("Creating partition 1... done");
 }
 full_format(dev,dsize);
 ui_log("Creating ext4 filesystem...");tui_progress("",50);
 sync();sleep(1);umount("/D");
 {int fd=open(dev,O_RDWR);if(fd>=0){ioctl(fd,BLKRRPART,0);close(fd);}}
 if(access("/C/System/mkfs.ext4",X_OK)!=0){snprintf(bsod_detail,256,"mkfs.ext4 missing from installer");bsod("SYSTEM_FILE_MISSING");}
 pid_t pid=fork();if(pid==0){
  setenv("MKE2FS_CONFIG","/C/System/mke2fs.conf",1);
  freopen("/C/System/tmp/mkfs.log","w",stdout);
  freopen("/C/System/tmp/mkfs.log","a",stderr);
  execl("/C/System/mkfs.ext4","mkfs.ext4","-F","-F","-q","-t","ext4","-L","PYTEXTOS",dev,NULL);_exit(127);}
 int st;waitpid(pid,&st,0);
 if(!WIFEXITED(st)||WEXITSTATUS(st)!=0){
  bsod_detail[0]=0;
  FILE*lf=fopen("/C/System/tmp/mkfs.log","r");
  if(lf){char line[256];while(fgets(line,256,lf)){line[strcspn(line,"\n")]=0;if(line[0]){strncpy(bsod_detail,line,255);break;}}fclose(lf);}
  if(!bsod_detail[0])snprintf(bsod_detail,256,"mkfs failed");
  bsod("FORMAT_FAILED");
 }
 ui_log("Creating ext4 filesystem... done");
 if(mount(dev,"/D","ext4",0,NULL)!=0)bsod("FILESYSTEM_CORRUPT");
 mkdir("/D/System",0755);mkdir("/D/System/Installer",0755);mkdir("/D/System/Legacy",0755);mkdir("/D/System/cmd",0755);mkdir("/D/System/tmp",0755);mkdir("/D/System/lib",0755);mkdir("/D/System/acc",0755);mkdir("/D/Apps",0755);mkdir("/D/System/boot",0755);mkdir("/D/System/boot/grub",0755);mkdir("/D/System/include",0755);
 copy_total=tree_size("/C/System/lib")+tree_size("/C/System/Installer")+tree_size("/C/System/Legacy")
  +tree_size("/C/System/init")+tree_size("/C/System/edit")+tree_size("/C/System/pgmlauncher")
  +tree_size("/C/System/cmd")+tree_size("/C/System/micropython")+tree_size("/C/Apps")+tree_size("/C/System/include")+tree_size("/C/startup.cmd")
  +tree_size("/C/System/boot/bzImage")+tree_size("/C/System/boot/initramfs.cpio.gz");
 copy_done=0;
 struct statvfs v;if(statvfs("/D",&v)==0&&(long long)v.f_bavail*v.f_frsize<copy_total)bsod("LOW_STORAGE_OUT");
 struct{const char*src;const char*dst;}files[]={
  {"/C/System/init","/D/System/init"},{"/C/System/edit","/D/System/edit"},
  {"/C/System/pgmlauncher","/D/System/pgmlauncher"},
  {"/C/System/mkfs.ext4","/D/System/mkfs.ext4"},
  {"/C/System/mke2fs.conf","/D/System/mke2fs.conf"},
  {"/C/System/cmd/interpret","/D/System/cmd/interpret"},
  {"/C/System/cmd/shell","/D/System/cmd/shell"},
  {"/C/System/micropython","/D/System/micropython"},
  {"/C/System/mpy-cross","/D/System/mpy-cross"},
  {"/C/startup.cmd","/D/startup.cmd"},
  {"/C/System/edit.ini","/D/System/edit.ini"},
  {"/C/System/VERSION.TXT","/D/System/VERSION.TXT"},
  {"/C/System/HELP.TXT","/D/System/HELP.TXT"},
  {"/C/System/boot/bzImage","/D/System/boot/bzImage"},
  {"/C/System/boot/initramfs.cpio.gz","/D/System/boot/initramfs.cpio.gz"},
  {"/C/System/boot/grub/grub.cfg","/D/System/boot/grub/grub.cfg"},
  {"/C/System/boot/extlinux.conf","/D/System/boot/extlinux.conf"},
  {"/C/System/boot/ldlinux.c32","/D/System/boot/ldlinux.c32"},
  {"/C/System/boot/mbr.bin","/D/System/boot/mbr.bin"},
  {"/C/System/boot/core.img","/D/System/boot/core.img"},
  {"/C/System/boot/boot.img","/D/System/boot/boot.img"},
  {"/C/System/extlinux","/D/System/extlinux"},
  {0,0}};
 for(int i=0;files[i].src;i++){char m[256];snprintf(m,256,"Copying %s...",files[i].dst);ui_log(m);
  if(access(files[i].src,F_OK)!=0){snprintf(m,256,"Copying %s... skipped",files[i].dst);ui_log(m);continue;}
  int ok=copyfile(files[i].src,files[i].dst);snprintf(m,256,"Copying %s... %s",files[i].dst,ok?"verified":"FAILED");ui_log(m);}
 copytree("/C/System/lib","/D/System/lib");
 copytree("/C/System/cmd","/D/System/cmd");
 copytree("/C/System/Installer","/D/System/Installer");
 copytree("/C/System/Legacy","/D/System/Legacy");
 copytree("/C/Apps","/D/Apps");
 copytree("/C/System/include","/D/System/include");
 copytree("/C/System/boot/grub","/D/System/boot/grub");
 ui_log("Installing bootloader...");
 if(!write_bootloader(drive)){if(!bsod_detail[0])snprintf(bsod_detail,256,"Could not write bootloader");bsod("INSTALL_FAILED");}
 ui_log("Installing bootloader... done");
 copy_total=0;
 FILE*f=fopen("/D/System/user.txt","w");if(f){fprintf(f,"%s\n%s\n",sysname,user);fclose(f);}
 char hash[65];sha256_hex(pass,hash);
 f=fopen("/D/System/acc/acctinf.sha256","w");if(f){fprintf(f,"%s\n",hash);fclose(f);}
 memset(pass,0,sizeof(pass));
 f=fopen("/D/System/logs.txt","w");if(f){fprintf(f,"00:00:00 - User installed PyTextOS.\n");fclose(f);}
 f=fopen("/D/System/syslogs.txt","w");if(f){fprintf(f,"00:00:00 - System finished installing.\n");fclose(f);}
 sync();ui_log("Done");tui_progress("Done",100);
 printf("\033[?25h\033[16;1H  Installed %s for %s on C:\n",sysname,user);
 umount("/D");sync();eject_iso();
 printf("  Install complete! Press ANY key to reboot...");fflush(stdout);wait_any_key();reboot(LINUX_REBOOT_CMD_RESTART);
}
void load_config(const char*base){char p[128];snprintf(p,128,"%s/System/user.txt",base);FILE*f=fopen(p,"r");if(!f)return;char l[128];if(fgets(l,128,f)){l[strcspn(l,"\n")]=0;strncpy(sysname,l,63);}if(fgets(l,128,f)){l[strcspn(l,"\n")]=0;strncpy(username,l,63);}fclose(f);}
void read_password(char*out,int max){
 struct termios o,t;tcgetattr(0,&o);t=o;t.c_lflag&=~(ICANON|ECHO);t.c_cc[VMIN]=1;t.c_cc[VTIME]=0;tcsetattr(0,TCSANOW,&t);
 int n=0;while(1){unsigned char c;if(read(0,&c,1)!=1)continue;
  if(c=='\r'||c=='\n'){printf("\n");break;}
  if((c==127||c==8)&&n>0){n--;printf("\b \b");fflush(stdout);continue;}
  if(c>=32&&c<127&&n<max-1){out[n++]=c;printf("*");fflush(stdout);}}
 out[n]=0;tcsetattr(0,TCSANOW,&o);
}
int login(){
 FILE*f=fopen("/C/System/acc/acctinf.sha256","r");
 if(!f)return 1;char stored[128];if(!fgets(stored,128,f)){fclose(f);bsod("ACCOUNT_CORRUPT");}fclose(f);stored[strcspn(stored,"\n\r ")]=0;
 if(strlen(stored)!=64)bsod("ACCOUNT_CORRUPT");
 int attempts=0;
 while(1){
  printf("\033[?25h\033[2J\033[H\n  PyTextOS 1.0 Login\n\n  Enter password: ");fflush(stdout);
  char pass[64];read_password(pass,64);
  char hash[65];sha256_hex(pass,hash);memset(pass,0,sizeof(pass));
  if(!strcmp(hash,stored)){ulog("logged in as",username);slog("user logged in.");return 1;}
  attempts++;ulog("entered a wrong password.","");slog("rejected a wrong password.");
  if(attempts>=5){
   printf("\n  Locked out. Wait 30 seconds.\n");
   for(int i=30;i>0;i--){printf("\r\033[K  %d... ",i);fflush(stdout);sleep(1);}
   printf("\n");attempts=0;
  }else{
   printf("\n  Incorrect password. Attempt %d of 5.\n",attempts);
   printf("  Press any key to try again...");fflush(stdout);wait_any_key();
  }
 }
}
void check_resources(){
 FILE*f=fopen("/C/System/proc/meminfo","r");long long avail=-1;char l[256];
 if(f){while(fgets(l,256,f))if(!strncmp(l,"MemAvailable",12)){avail=atoll(strchr(l,':')+1);break;}fclose(f);}
 if(avail>=0&&avail<8192)bsod("OUT_OF_RAM");
 if(avail>=0&&avail<32768)bsod("LOW_RAM");
 if(installed_flag){struct statvfs v;if(statvfs("/C",&v)==0&&(long long)v.f_bavail*v.f_frsize<1048576)bsod("LOW_STORAGE_OUT");}
}
int shell_exec(char*line){
 trim(line);if(!line[0])return 0;
 char cmd[64]="",arg[192]="";sscanf(line,"%63s %191[^\n]",cmd,arg);
 char cwd[256];getcwd(cwd,sizeof(cwd));
 {char m[512];snprintf(m,512,"ran command %s",line);ulog("",m);}
 if(!strcasecmp(cmd,"restart")||!strcasecmp(cmd,"reboot")){slog("restarted.");sync();reboot(LINUX_REBOOT_CMD_RESTART);return 1;}
 else if(!strcasecmp(cmd,"exit")){if(in_cmd)return 2;slog("shut down.");sync();reboot(LINUX_REBOOT_CMD_POWER_OFF);return 1;}
 else if(!strcasecmp(cmd,"help"))show_help(arg);
 else if(!strcasecmp(cmd,"errors")){for(int i=0;errors[i].id;i++)printf("%s  %s\n",errors[i].code,errors[i].id);}
 else if(!strcasecmp(cmd,"bsod"))bsod(arg[0]?arg:"UNKNOWN_ERROR");
 else if(!strcasecmp(cmd,"install")&&!installed_flag)installer();
 else if(!strcasecmp(cmd,"whoami"))printf("System: %s\nUsername: %s\n",sysname,username);
 else if(!strcasecmp(cmd,"legacy"))run_cmd("/C/System/Legacy/legacy.cmd");
 else if(!strcasecmp(cmd,"sysinfo"))sysinfo();
 else if(!strcasecmp(cmd,"diskinfo"))diskinfo();
 else if(!strcasecmp(cmd,"sge"))launch("/C/Apps/sgedemo",NULL,NULL);
 else if(!strcasecmp(cmd,"taskmgr")||!strcasecmp(cmd,"tasklist"))tasklist();
 else if(!strcasecmp(cmd,"mktsk"))mktask(arg);
 else if(!strcasecmp(cmd,"killtask"))killtask(arg);
 else if(!strcasecmp(cmd,"pathmgr"))pathmgr(arg);
 else if(!strcasecmp(cmd,"sysmnt"))sysmnt(arg);
 else if(!strcasecmp(cmd,"mpy")){char r[256];rpath(arg,r);if(access("/C/System/micropython",X_OK)==0)launch("/C/System/micropython",r,NULL);else printf("MPY: MicroPython not bundled in this build.\n");}
 else if(!strcasecmp(cmd,"mpy-cross")){if(access("/C/System/mpy-cross",X_OK)==0)launch("/C/System/mpy-cross",arg,NULL);else printf("MPY-CROSS: not bundled in this build.\n");}
 else if(!strcasecmp(cmd,"datetime")){time_t t=time(NULL);struct tm*tm=localtime(&t);char b[128];strftime(b,128,"%B %d, %Y - %I:%M %p",tm);printf("%s\n",b);}
 else if(!strcasecmp(cmd,"mkcmd")){char path[256];snprintf(path,256,"%s%s",arg,strstr(arg,".cmd")?"":".cmd");if(access(path,F_OK)!=0){FILE*f=fopen(path,"w");if(f){fprintf(f,"# %s\nprint(\"hello\")\n",path);fclose(f);}}run_edit(path,1,0);}
 else if(!strcasecmp(cmd,"run"))run_cmd(arg);
 else if(strstr(cmd,".cmd"))run_cmd(cmd);
 else if(!strcasecmp(cmd,"ls")||!strcasecmp(cmd,"dir"))lsdir(arg[0]?arg:".");
 else if(!strcasecmp(cmd,"cd.."))chdir("..");
 else if(!strcasecmp(cmd,"cd")){if(arg[0]){char r[256];rpath(arg,r);if(chdir(r)!=0)printf("no dir: %s\n",arg);}else printf("%s\n",cwd);}
 else if(!strcasecmp(cmd,"pwd"))printf("%s\n",cwd);
 else if(!strcasecmp(cmd,"mkdir")||!strcasecmp(cmd,"md")){if(mkdir(arg,0755)!=0)printf("mkdir failed: %s\n",arg);}
 else if(!strcasecmp(cmd,"rmdir")||!strcasecmp(cmd,"rd")){char r[256];rpath(arg,r);if(is_system_path(r))printf("Protected: system folder cannot be deleted.\n");else if(rmdir(r)!=0)printf("rmdir failed\n");}
 else if(!strcasecmp(cmd,"del")||!strcasecmp(cmd,"rm")){char r[256];rpath(arg,r);if(is_system_path(r))printf("Protected: system file cannot be deleted.\n");else if(file_in_use(r))printf("File in use: %s\n",r);else if(remove(r)!=0)printf("del failed\n");}
 else if(!strcasecmp(cmd,"copy")){char a[128],b[128];if(sscanf(arg,"%127s %127s",a,b)==2){char r[256];rpath(a,r);copyfile(r,b);}else printf("usage: copy src dst\n");}
 else if(!strcasecmp(cmd,"move")||!strcasecmp(cmd,"ren")){char a[128],b[128];if(sscanf(arg,"%127s %127s",a,b)==2){char r[256];rpath(a,r);if(is_system_path(r))printf("Protected: system file cannot be moved.\n");else if(file_in_use(r))printf("File in use.\n");else if(rename(r,b)!=0)printf("move failed\n");}}
 else if(!strcasecmp(cmd,"cat")||!strcasecmp(cmd,"type"))catfile(arg);
 else if(!strcasecmp(cmd,"edit"))run_edit(arg[0]?arg:"/C/untitled.txt",strstr(arg,".cmd")!=NULL,1);
 else if(!strcasecmp(cmd,"clear")||!strcasecmp(cmd,"cls"))printf("\033[2J\033[H");
 else if(!strcasecmp(cmd,"files"))lsdir("/C");
 else if(!strcasecmp(cmd,"calc")){printf("calc> ");fflush(stdout);char l[128];fgets(l,128,stdin);int a,b;char op;if(sscanf(l,"%d %c %d",&a,&op,&b)==3)printf("= %d\n",op=='+'?a+b:op=='-'?a-b:op=='*'?a*b:b?a/b:0);}
 else if(!strcasecmp(cmd,"tictactoe")){char bd[9]={'1','2','3','4','5','6','7','8','9'};int t=0;while(1){printf("\n %c|%c|%c\n -+-+-\n %c|%c|%c\n -+-+-\n %c|%c|%c\n%c 1-9 0=quit: ",bd[0],bd[1],bd[2],bd[3],bd[4],bd[5],bd[6],bd[7],bd[8],t%2?'O':'X');fflush(stdout);char l[16];fgets(l,16,stdin);int p=atoi(l);if(!p)break;if(p>=1&&p<=9&&bd[p-1]!='X'&&bd[p-1]!='O'){bd[p-1]=t%2?'O':'X';t++;}}}
 else if(!strcasecmp(cmd,"ver"))printf("%s build %s x86_64\n",sysname,BUILD);
 else if(!strcasecmp(cmd,"echo"))printf("%s\n",arg);
 else if(path_run(cmd,arg)){}
 else printf("unknown: %s (type help)\n",cmd);
 fflush(stdout);return 0;
}
void crash_handler(int sig){(void)sig;bsod("SHELL_CRASHED");}
int main(){
 boot_time=time(NULL);
 signal(SIGCHLD,SIG_IGN);
 signal(SIGSEGV,crash_handler);signal(SIGABRT,crash_handler);signal(SIGBUS,crash_handler);signal(SIGFPE,crash_handler);signal(SIGILL,crash_handler);
 prctl(PR_SET_NAME,"PyTextOS",0,0,0);
 mount("proc","/C/System/proc","proc",0,NULL);mount("sysfs","/C/System/sys","sysfs",0,NULL);mount("devtmpfs","/C/System/dev","devtmpfs",0,NULL);
 setvar("PATH","/C/System:/C/System/cmd:/C/System/Legacy:/C/Apps:/C");
 char names[16][32];long long sizes[16];int nd=scan_drives(names,sizes);
 int installed=0;char instdev[128]="";
 mkdir("/D",0755);
 for(int i=0;i<nd;i++){
  struct Part parts[32];int np=list_parts(parts);
  for(int j=0;j<np;j++){
   if(parts[j].drive!=i+1)continue;
   char dev[128];snprintf(dev,128,"/C/System/dev/%s",parts[j].dev);umount("/D");
   if(mount(dev,"/D","ext4",0,NULL)==0){if(access("/D/System/user.txt",F_OK)==0){installed=1;strncpy(instdev,dev,127);load_config("/D");umount("/D");break;}umount("/D");}
  }
  if(installed)break;
 }
 if(installed){installed_flag=1;mount(instdev,"/C","ext4",0,NULL);char letter='D';
  for(int i=0;i<nd;i++){char dev[128];snprintf(dev,128,"/C/System/dev/%s",names[i]);if(!strcmp(dev,instdev))continue;char mp[8];snprintf(mp,8,"/%c",letter++);mkdir(mp,0755);mount(dev,mp,"ext4",0,NULL);}
  mkdir("/C/System/proc",0755);mkdir("/C/System/sys",0755);mkdir("/C/System/dev",0755);mkdir("/C/System/tmp",0755);
  mount("proc","/C/System/proc","proc",0,NULL);mount("sysfs","/C/System/sys","sysfs",0,NULL);mount("devtmpfs","/C/System/dev","devtmpfs",0,NULL);
  if(access("/C/System/init",X_OK)!=0)bsod("FAILED_TO_START");
  slog("started PyTextOS.");
 }
 setenv("TERM","linux",1);setenv("HOME","/C",1);setenv("MICROPYPATH","/C/System/lib:/C/Apps:.",1);chdir("/C");
 printf("\033[?25l\033[2J\033[H\n\n  Starting PyTextOS...\n");fflush(stdout);
 check_resources();
 if(!installed&&nd>=1){printf("  No installation found. Starting installer...\n");installer();}
 else if(!installed)bsod("DISK_NOT_FOUND");
 else{
  login();
  printf("\033[?25h\033[2J\033[H");
  printf("Welcome to PyTextOS 1.0\n");
  printf("Build %s\n\n",BUILD);
  printf("Type 'HELP' for commands\n");
  for(int i=0;i<27;i++)printf("\xE2\x94\x80");
  printf("\n\n");
  if(access("/C/startup.cmd",F_OK)==0)run_cmd("/C/startup.cmd");
 }
 char line[256];
 while(1){
  char cwd[256];getcwd(cwd,sizeof(cwd));
  printf("\033[?25h%s/> ",cwd);fflush(stdout);
  if(!fgets(line,sizeof(line),stdin))continue;
  line[strcspn(line,"\n")]=0;
  check_resources();
  shell_exec(line);
 }
 return 0;
}
EOF_SHELL
cd ~/linux-6.18.67
bash ./scripts/config \
-e EXT4_FS -e FAT_FS -e VFAT_FS -e EXFAT_FS -e ISO9660_FS -e TMPFS -e NLS_CODEPAGE_437 -e NLS_ISO8859_1 -e NLS_UTF8 \
-e ACPI -e PCI -e PNP -e DMI \
-e ATA -e ATA_PIIX -e SATA_AHCI -e PATA_AMD -e PATA_ATIIXP -e PATA_JMICRON -e PATA_MARVELL -e PATA_NV -e PATA_SIS -e PATA_VIA -e ATA_SFF -e ATA_BMDMA \
-e BLK_DEV_SD -e BLK_DEV_SR -e SCSI -e BLK_DEV_NVME -e NVME_MULTIPATH \
-e MMC -e MMC_BLOCK -e MMC_SDHCI -e MMC_SDHCI_PCI -e MMC_SDHCI_ACPI \
-e USB -e USB_XHCI_HCD -e USB_EHCI_HCD -e USB_EHCI_PCI -e USB_OHCI_HCD -e USB_OHCI_HCD_PCI -e USB_UHCI_HCD -e USB_STORAGE -e USB_UAS -e USB_HID -e HID -e HID_GENERIC -e USB_ACM \
-e INPUT -e INPUT_KEYBOARD -e KEYBOARD_ATKBD -e INPUT_MOUSE -e MOUSE_PS2 -e SERIO -e SERIO_I8042 \
-e FONTS -e FONT_8x16 -e VGA_CONSOLE -e VT -e VT_CONSOLE -e FRAMEBUFFER_CONSOLE -e FB -e FB_VESA -e FB_EFI -e FB_SIMPLE \
-e RTC_CLASS -e RTC_DRV_CMOS -e RTC_DRV_EFI \
-e NET -e ETHERNET -e E1000 -e E1000E -e R8169 -e 8139TOO -e PCNET32 \
-e VIRTIO -e VIRTIO_PCI -e VIRTIO_BLK -e VIRTIO_NET -e HW_RANDOM_VIRTIO \
-e I2C -e HWMON -e THERMAL -e CPU_FREQ \
-e WATCHDOG -e WATCHDOG_CORE -e ITCO_WDT -e SP5100_TCO \
-e STACKPROTECTOR -e STACKPROTECTOR_STRONG -e FORTIFY_SOURCE -e RANDOMIZE_BASE -e INIT_ON_ALLOC_DEFAULT_ON -e SLAB_FREELIST_HARDENED -e SHUFFLE_PAGE_ALLOCATOR -e DETECT_HUNG_TASK -e SOFTLOCKUP_DETECTOR -e HARDLOCKUP_DETECTOR -e PANIC_TIMEOUT \
-d DRM -d SOUND -d SND -d X86_VERBOSE_BOOTUP
make olddefconfig && make -j6
cp arch/x86/boot/bzImage /mnt/c/sysrey/bzImage
perl -0777 -i -pe 's/Decompressing Linux\.\.\. /Starting PyTextOS...   /g; s/Parsing ELF\.\.\. /" "x length($&)/ge; s/Performing relocations\.\.\. /" "x length($&)/ge; s/Booting the kernel/Starting PyTextOS.../g' /mnt/c/sysrey/bzImage
cp /mnt/c/sysrey/bzImage ~/myos/rootfs/C/System/boot/bzImage
cp $(which mkfs.ext4) ~/myos/rootfs/C/System/mkfs.ext4
ldd $(which mkfs.ext4) | awk '/=>/{print $3}' | while read l; do cp "$l" ~/myos/rootfs/C/System/lib/ || true; done
cp /lib/ld-musl-x86_64.so.1 ~/myos/rootfs/C/System/lib/
patchelf --set-interpreter /C/System/lib/ld-musl-x86_64.so.1 --set-rpath /C/System/lib ~/myos/rootfs/C/System/mkfs.ext4 || true
EXT=$(find /usr /sbin -name extlinux -type f 2>/dev/null | head -1)
echo "extlinux at: $EXT"
cp "$EXT" ~/myos/rootfs/C/System/extlinux
ldd "$EXT" | awk '/=>/{print $3}' | while read l; do cp "$l" ~/myos/rootfs/C/System/lib/ || true; done
patchelf --set-interpreter /C/System/lib/ld-musl-x86_64.so.1 --set-rpath /C/System/lib ~/myos/rootfs/C/System/extlinux || true
cp /usr/share/syslinux/mbr.bin ~/myos/rootfs/C/System/boot/mbr.bin
cp /usr/share/syslinux/ldlinux.c32 ~/myos/rootfs/C/System/boot/ldlinux.c32
cat > ~/myos/rootfs/C/System/boot/extlinux.conf << 'EOF_EXT'
SAY Starting PyTextOS...
DEFAULT pytextos
PROMPT 0
TIMEOUT 0
LABEL pytextos
  KERNEL /System/boot/bzImage
  INITRD /System/boot/initramfs.cpio.gz
  APPEND console=tty0 quiet loglevel=0 rdinit=/C/System/init nomodeset logo.nologo vt.global_cursor_default=0 panic=5 oops=panic reboot=t printk.time=0 hung_task_panic=1 softlockup_panic=1
EOF_EXT
ls -lh ~/myos/rootfs/C/System/extlinux ~/myos/rootfs/C/System/boot/mbr.bin ~/myos/rootfs/C/System/boot/ldlinux.c32
if which micropython >/dev/null 2>&1; then
  cp $(which micropython) ~/myos/rootfs/C/System/micropython
  ldd $(which micropython) | awk '/=>/{print $3}' | while read l; do cp "$l" ~/myos/rootfs/C/System/lib/ || true; done
  patchelf --set-interpreter /C/System/lib/ld-musl-x86_64.so.1 --set-rpath /C/System/lib ~/myos/rootfs/C/System/micropython || true
  echo "micropython bundled"
cp /mnt/c/sysrey/sge_api/C/System/lib/sge.py ~/myos/rootfs/C/System/lib/sge.py
cp /mnt/c/sysrey/sge_api/C/Apps/hello.py ~/myos/rootfs/C/Apps/hello.py
else echo "WARNING micropython not found in Alpine"; fi
if which mpy-cross >/dev/null 2>&1; then cp $(which mpy-cross) ~/myos/rootfs/C/System/mpy-cross; patchelf --set-interpreter /C/System/lib/ld-musl-x86_64.so.1 --set-rpath /C/System/lib ~/myos/rootfs/C/System/mpy-cross || true; fi
cp -r /usr/lib/grub/i386-pc/* ~/myos/rootfs/C/System/boot/grub/i386-pc/
grep -rl 'Welcome to GRUB' ~/myos/rootfs/C/System/boot/grub/i386-pc/ | while read f; do perl -0777 -i -pe 's/Welcome to GRUB!/" " x 16/ge' "$f"; done
cd ~/myos/rootfs/C/System/boot/grub/i386-pc
KEEP="normal linux configfile search search_label search_fs_uuid search_fs_file ext2 fat part_msdos part_gpt biosdisk echo test ls cat reboot halt sleep bufio relocator mmap datetime diskfilter file fshelp gettext gzio keystatus loadenv loopback memdisk parttool password pbkdf2 priority_queue progress read regexp serial setjmp terminal terminfo time trig true video boot chain cmp cpuid disk elf font hdparm pci play scsi setpci usb usb_keyboard vbe vga vga_text video_bochs video_cirrus video_fb blocklist drivemap multiboot rom tpm help minicmd"
for f in *.mod *.module; do [ -e "$f" ] || continue; base="${f%.*}"; keep=0; for k in $KEEP; do [ "$base" = "$k" ] && keep=1; done; [ $keep -eq 0 ] && rm -f "$f"; done
echo "GRUB modules left: $(ls *.mod 2>/dev/null | wc -l)"
cd ~
cp /usr/lib/grub/i386-pc/boot.img ~/myos/rootfs/C/System/boot/boot.img
cat > ~/myos/embed.cfg << 'EOF_EMBED'
search --no-floppy --label PYTEXTOS --set=root
set prefix=($root)/System/boot/grub
configfile $prefix/grub.cfg
EOF_EMBED
grub-mkimage -O i386-pc -o ~/myos/rootfs/C/System/boot/core.img -c ~/myos/embed.cfg -p /System/boot/grub biosdisk part_msdos part_gpt ext2 fat normal linux configfile search search_label echo test ls cat reboot halt sleep
cat > ~/myos/rootfs/C/System/boot/grub/grub.cfg << 'EOF_GRUBCFG'
set timeout=0
set timeout_style=hidden
set default=0
set menu_color_normal=white/black
set menu_color_highlight=white/black
set color_normal=white/black
menuentry "Starting PyTextOS..." {
  search --no-floppy --label PYTEXTOS --set=root
  set gfxpayload=text
  linux /System/boot/bzImage console=tty0 quiet loglevel=0 rdinit=/C/System/init nomodeset logo.nologo vt.global_cursor_default=0 panic=5 oops=panic reboot=t printk.time=0 hung_task_panic=1 softlockup_panic=1
  initrd /System/boot/initramfs.cpio.gz
}
EOF_GRUBCFG
gcc -static -Os -s ~/myos/edit.c -o ~/myos/rootfs/C/System/edit
gcc -static -Os -s ~/myos/pgmlauncher.c -o ~/myos/rootfs/C/System/pgmlauncher
gcc -static -Os -s ~/myos/interpret.c -o ~/myos/rootfs/C/System/cmd/interpret
gcc -static -Os -s -I"$HOME/myos/rootfs/C/System/include" ~/myos/sgedemo.c -o ~/myos/rootfs/C/Apps/sgedemo
gcc -static -Os -s ~/myos/shell.c -o ~/myos/rootfs/C/System/init
cp ~/myos/rootfs/C/System/init ~/myos/rootfs/C/System/cmd/shell
ls -lh ~/myos/rootfs/C/System/init ~/myos/rootfs/C/Apps/sgedemo
rm -f ~/myos/rootfs/C/System/boot/initramfs.cpio.gz
cd ~/myos/rootfs && find . | cpio -o -H newc | gzip -9 > ~/myos/initramfs-inner.cpio.gz
cp ~/myos/initramfs-inner.cpio.gz ~/myos/rootfs/C/System/boot/initramfs.cpio.gz
cd ~/myos/rootfs && find . | cpio -o -H newc | gzip -9 > ~/myos/initramfs.cpio.gz
cp ~/myos/initramfs.cpio.gz /mnt/c/sysrey/initramfs.cpio.gz
cd ~
mkdir -p ~/myos/iso/boot/grub
cp /mnt/c/sysrey/bzImage ~/myos/iso/boot/bzImage
cp ~/myos/initramfs.cpio.gz ~/myos/iso/boot/initramfs.cpio.gz
cat > ~/myos/iso/boot/grub/grub.cfg << 'EOF_GRUB'
set timeout=0
set timeout_style=hidden
set default=0
set menu_color_normal=white/black
set menu_color_highlight=white/black
set color_normal=white/black
menuentry "Starting PyTextOS..." {
  set gfxpayload=text
  linux /boot/bzImage console=tty0 quiet loglevel=0 rdinit=/C/System/init nomodeset logo.nologo vt.global_cursor_default=0 pytextos_installer=1 panic=5 oops=panic reboot=t printk.time=0 hung_task_panic=1 softlockup_panic=1
  initrd /boot/initramfs.cpio.gz
}
EOF_GRUB
rm -rf ~/myos/grub-patched && mkdir -p ~/myos/grub-patched
cp -r /usr/lib/grub/i386-pc ~/myos/grub-patched/
grep -rl 'Welcome to GRUB' ~/myos/grub-patched/i386-pc/ | while read f; do perl -0777 -i -pe 's/Welcome to GRUB!/" " x 16/ge' "$f"; echo "patched $f"; done
grub-mkrescue -d ~/myos/grub-patched/i386-pc -o /mnt/c/sysrey/PyTextOS.iso ~/myos/iso
ls -lh /mnt/c/sysrey/PyTextOS.iso
cd ~
echo "=== BUILD DONE $BUILD NO GPU ==="
