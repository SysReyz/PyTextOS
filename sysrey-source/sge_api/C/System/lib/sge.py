# SGE - Simple Graphics Engine for PyTextOS
# tkinter but easy. Graphics + TUI, same code.
import sys, os

COLORS = {
 "black":(0,0,0),"blue":(0,0,170),"green":(0,170,0),"cyan":(0,170,170),
 "red":(170,0,0),"magenta":(170,0,170),"brown":(170,85,0),"gray":(170,170,170),
 "darkgray":(85,85,85),"lightblue":(85,85,255),"lightgreen":(85,255,85),
 "lightcyan":(85,255,255),"lightred":(255,85,85),"lightmagenta":(255,85,255),
 "yellow":(255,255,85),"white":(255,255,255),
}
ANSI = {"black":30,"red":31,"green":32,"brown":33,"blue":34,"magenta":35,"cyan":36,"gray":37,
"darkgray":90,"lightred":91,"lightgreen":92,"yellow":93,"lightblue":94,"lightmagenta":95,"lightcyan":96,"white":97}
ANSI_BG = dict((k,v+10) for k,v in ANSI.items())

FONT = {
"A":[" # ","# #","###","# #","# #"],"B":["## ","# #","## ","# #","## "],
"C":[" ##","#  ","#  ","#  "," ##"],"D":["## ","# #","# #","# #","## "],
"E":["###","#  ","## ","#  ","###"],"F":["###","#  ","## ","#  ","#  "],
"G":[" ##","#  ","# #","# #"," ##"],"H":["# #","# #","###","# #","# #"],
"I":["###"," # "," # "," # ","###"],"J":["  #","  #","  #","# #"," # "],
"K":["# #","# #","## ","# #","# #"],"L":["#  ","#  ","#  ","#  ","###"],
"M":["# #","###","###","# #","# #"],"N":["# #","###","###","###","# #"],
"O":[" # ","# #","# #","# #"," # "],"P":["## ","# #","## ","#  ","#  "],
"Q":[" # ","# #","# #","## #"," ##"],"R":["## ","# #","## ","# #","# #"],
"S":[" ##","#  "," # ","  #","## "],"T":["###"," # "," # "," # "," # "],
"U":["# #","# #","# #","# #"," # "],"V":["# #","# #","# #","# #"," # "],
"W":["# #","# #","###","###","# #"],"X":["# #","# #"," # ","# #","# #"],
"Y":["# #","# #"," # "," # "," # "],"Z":["###","  #"," # ","#  ","###"],
"0":["###","# #","# #","# #","###"],"1":[" # ","## "," # "," # ","###"],
"2":["## ","  #"," # ","#  ","###"],"3":["## ","  #"," # ","  #","## "],
"4":["# #","# #","###","  #","  #"],"5":["###","#  ","## ","  #","## "],
"6":[" ##","#  ","## ","# #"," # "],"7":["###","  #"," # "," # "," # "],
"8":[" # ","# #"," # ","# #"," # "],"9":[" # ","# #"," ##","  #","## "],
" ":["   "]*5,"!":[" # "," # "," # ","   "," # "],"?":["## ","  #"," # ","   "," # "],
".":["   ","   ","   ","   "," # "],",":["   ","   ","   "," # ","#  "],
":":["   "," # ","   "," # ","   "],"-":["   ","   ","###","   ","   "],
"+":["   "," # ","###"," # ","   "],"="":["   ","###","   ","###","   "],
"/":["  #","  #"," # ","#  ","#  "],"(":["  #"," # "," # "," # ","  #"],
")":["#  "," # "," # "," # ","#  "],"'":[" # "," # ","   ","   ","   "],
'"':["# #","# #","   ","   ","   "],"_":["   ","   ","   ","   ","###"],
"*":["# #"," # ","# #","   ","   "],"<":["  #"," # ","#  "," # ","  #"],
">":["#  "," # ","  #"," # ","#  "],"[":[" ##"," # "," # "," # "," ##"],
"]":["## "," # "," # "," # ","## "],"%":["# #","  #"," # ","#  ","# #"],
}

_mode = "tui"
_bg = "black"
_widgets = []
_focus = 0
_fb = None
_w = 640
_h = 480
_bpp = 32
_stride = 2560
_old_term = None

class Entry:
    def __init__(self, label):
        self.label = label
        self.value = ""
    def get(self):
        return self.value

class Check:
    def __init__(self, label, value=False):
        self.label = label
        self.value = value
    def get(self):
        return self.value

def _rgb(c):
    if isinstance(c, tuple):
        return c
    return COLORS.get(str(c).lower(), (255,255,255))

def init(mode="auto"):
    global _mode, _fb, _w, _h, _bpp, _stride
    _mode = "tui"
    if mode in ("auto", "gfx"):
        try:
            f = open("/sys/class/graphics/fb0/virtual_size")
            s = f.read().strip().split(",")
            f.close()
            _w, _h = int(s[0]), int(s[1])
            f = open("/sys/class/graphics/fb0/bits_per_pixel")
            _bpp = int(f.read().strip())
            f.close()
            try:
                f = open("/sys/class/graphics/fb0/stride")
                _stride = int(f.read().strip())
                f.close()
            except:
                _stride = _w * (_bpp // 8)
            _fb = open("/dev/fb0", "r+b")
            _mode = "gfx"
        except:
            if mode == "gfx":
                raise
            _mode = "tui"
    if _mode == "tui":
        try:
            import termios, tty
            global _old_term
            _old_term = termios.tcgetattr(0)
            tty.setraw(0)
        except:
            pass
        sys.stdout.write("\x1b[?25l")
    draw()

def close():
    if _mode == "tui":
        sys.stdout.write("\x1b[0m\x1b[2J\x1b[H\x1b[?25h")
        try:
            import termios
            if _old_term:
                termios.tcsetattr(0, termios.TCSADRAIN, _old_term)
        except:
            pass
    if _fb:
        try:
            _fb.close()
        except:
            pass

def bg(color):
    global _bg
    _bg = str(color).lower()
    draw()

def clear():
    global _widgets, _focus
    _widgets = []
    _focus = 0
    draw()

def text(txt, color="white", size=2):
    _widgets.append(("text", str(txt), str(color).lower(), int(size)))
    draw()

def button(txt, sizeX, sizeY, func):
    _widgets.append(("button", str(txt), int(sizeX), int(sizeY), func))
    draw()

def space(n=20):
    _widgets.append(("space", int(n)))
    draw()

def entry(label=""):
    e = Entry(str(label))
    _widgets.append(("entry", e))
    draw()
    return e

def check(label, value=False):
    c = Check(str(label), bool(value))
    _widgets.append(("check", c))
    draw()
    return c

def _focusables():
    return [i for i,w in enumerate(_widgets) if w[0] in ("button","entry","check")]

def _px(x, y, color):
    if x < 0 or y < 0 or x >= _w or y >= _h:
        return
    r,g,b = _rgb(color)
    if _bpp == 32:
        data = bytes([b,g,r,255])
    elif _bpp == 24:
        data = bytes([b,g,r])
    elif _bpp == 16:
        v = ((r>>3)<<11) | ((g>>2)<<5) | (b>>3)
        data = bytes([v & 255, v >> 8])
    else:
        return
    _fb.seek(y*_stride + x*(_bpp//8))
    _fb.write(data)

def _rect(x, y, w, h, color):
    r,g,b = _rgb(color)
    if _bpp == 32:
        row = bytes([b,g,r,255]) * w
    elif _bpp == 24:
        row = bytes([b,g,r]) * w
    elif _bpp == 16:
        v = ((r>>3)<<11) | ((g>>2)<<5) | (b>>3)
        row = bytes([v & 255, v >> 8]) * w
    else:
        return
    for yy in range(y, y+h):
        if 0 <= yy < _h:
            _fb.seek(yy*_stride + x*(_bpp//8))
            _fb.write(row)

def _gtext(x, y, txt, color, size):
    scale = max(1, size)
    cx = x
    for ch in str(txt).upper():
        glyph = FONT.get(ch, FONT["?"])
        for gy in range(5):
            for gx in range(3):
                if glyph[gy][gx] == "#":
                    _rect(cx+gx*scale*2, y+gy*scale*3, scale*2, scale*3, color)
        cx += scale*8

def _gtext_w(txt, size):
    return len(str(txt)) * max(1,size) * 8

def _draw_gfx():
    _rect(0, 0, _w, _h, _bg)
    y = 30
    focus_list = _focusables()
    focused = focus_list[_focus] if focus_list and _focus < len(focus_list) else -1
    for i,w in enumerate(_widgets):
        if w[0] == "text":
            tw = _gtext_w(w[1], w[3])
            _gtext((_w-tw)//2, y, w[1], w[2], w[3])
            y += w[3]*18 + 14
        elif w[0] == "space":
            y += w[1]
        elif w[0] == "button":
            bw, bh = w[2], w[3]
            x = (_w-bw)//2
            _rect(x, y, bw, bh, "gray" if i == focused else "darkgray")
            _rect(x, y, bw, 3, "white" if i == focused else "gray")
            _rect(x, y+bh-3, bw, 3, "black")
            tw = _gtext_w(w[1], 2)
            _gtext((_w-tw)//2, y+(bh-30)//2, w[1], "black" if i == focused else "white", 2)
            y += bh + 16
        elif w[0] == "entry":
            e = w[1]
            label = e.label + ": " + e.value + ("_" if i == focused else "")
            tw = _gtext_w(label, 2)
            _rect((_w-360)//2, y, 360, 44, "white" if i == focused else "gray")
            _gtext((_w-tw)//2, y+8, label, "black", 2)
            y += 60
        elif w[0] == "check":
            c = w[1]
            label = ("[X] " if c.value else "[ ] ") + c.label
            tw = _gtext_w(label, 2)
            _gtext((_w-tw)//2, y, label, "yellow" if i == focused else "white", 2)
            y += 50
    try:
        _fb.flush()
    except:
        pass

def _draw_tui():
    out = ["\x1b[2J\x1b[H"]
    out.append("\x1b[%d;%dm" % (ANSI_BG.get(_bg,40), 97))
    focus_list = _focusables()
    focused = focus_list[_focus] if focus_list and _focus < len(focus_list) else -1
    for i,w in enumerate(_widgets):
        if w[0] == "text":
            out.append("\x1b[%dm" % ANSI.get(w[2],97))
            out.append(w[1].center(80) + "\r\n")
            if w[3] >= 3:
                out.append("\r\n")
        elif w[0] == "space":
            out.append("\r\n" * max(1, w[1]//20))
        elif w[0] == "button":
            label = "[ " + w[1] + " ]"
            if i == focused:
                out.append("\x1b[7m" + label.center(80) + "\x1b[27m\r\n")
            else:
                out.append(label.center(80) + "\r\n")
        elif w[0] == "entry":
            e = w[1]
            label = e.label + ": [" + e.value + ("_" if i == focused else "") + "]"
            out.append(label.center(80) + "\r\n")
        elif w[0] == "check":
            c = w[1]
            label = ("[X] " if c.value else "[ ] ") + c.label
            if i == focused:
                out.append("\x1b[7m" + label.center(80) + "\x1b[27m\r\n")
            else:
                out.append(label.center(80) + "\r\n")
    out.append("\x1b[0m")
    sys.stdout.write("".join(out))

def draw():
    if _mode == "gfx" and _fb:
        _draw_gfx()
    elif _mode == "tui":
        _draw_tui()

def _read_key():
    try:
        ch = os.read(0, 1)
    except:
        ch = sys.stdin.read(1)
        if isinstance(ch, str):
            ch = ch.encode()
    if not ch:
        return ""
    if ch == b"\x1b":
        try:
            rest = os.read(0, 2)
        except:
            rest = b""
        if rest == b"[A":
            return "up"
        if rest == b"[B":
            return "down"
        if rest == b"[C":
            return "right"
        if rest == b"[D":
            return "left"
        return "esc"
    try:
        return ch.decode()
    except:
        return ""

def run():
    global _focus
    draw()
    while True:
        k = _read_key()
        focus_list = _focusables()
        if not focus_list:
            if k in ("q", "esc"):
                break
            continue
        if _focus >= len(focus_list):
            _focus = 0
        current = _widgets[focus_list[_focus]]
        if k in ("\t", "down", "right"):
            _focus = (_focus + 1) % len(focus_list)
        elif k in ("up", "left"):
            _focus = (_focus - 1) % len(focus_list)
        elif current[0] == "entry" and k not in ("\r", "\n"):
            e = current[1]
            if k in ("\x7f", "\x08"):
                e.value = e.value[:-1]
            elif len(k) == 1 and k >= " ":
                e.value += k
            elif k == "esc":
                break
        elif k in ("\r", "\n", " "):
            if current[0] == "button":
                current[4]()
            elif current[0] == "check":
                current[1].value = not current[1].value
            elif current[0] == "entry":
                _focus = (_focus + 1) % len(focus_list)
        elif k in ("q", "esc"):
            break
        draw()
    close()
