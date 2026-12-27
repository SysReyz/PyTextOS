import time

# === GLOBALS ===
current_user = "LucyDog"
current_pass = "DC.sxd1"
free_storage_mb = 100.00
os_files = {}  # Nested structure: {folder: {file: content or subfolder: {}}}
recent_files = []
active_programs = []

# Backup for recovery
backup_user = None
backup_pass = None
backup_files = {}
backup_storage = 100.00

def clear_screen():
    print("\033c", end="")

def update_recent(path):
    global recent_files
    if path in recent_files:
        recent_files.remove(path)
    recent_files.insert(0, path)
    if len(recent_files) > 5:
        recent_files = recent_files[:5]

def is_folder(item):
    return isinstance(item, dict)
    
def login():
    global current_user, current_pass
    attempts = 0
    max_attempts = 5
    while True:
        username = input("Username: ")
        password = input("Password: ")
        if username == current_user and password == current_pass:
            print(f"Welcome to PytextOS, {current_user}!")
            return True
        else:
            attempts += 1
            print(" Error code: 10, Invalid credentials.")
            if attempts >= max_attempts:
                print("Error code: 11, Too many failed attempts.")
                for i in range(10, 0, -1):
                    print(f" Error code: 11A, Device locked, wait {i} sec", end="\r")
                    time.sleep(1)
                print("\nTry again.")
                attempts = 0

def logout():
    global current_user, current_pass, os_files, free_storage_mb
    global backup_user, backup_pass, backup_files, backup_storage
    print("--- Log Out ---")
    new_user = input("New username: ").strip()
    new_pass = input("New password: ").strip()
    confirm = input("Confirm? (Y/N): ").strip().lower()
    if confirm == "y":
        backup_user, backup_pass = current_user, current_pass
        backup_files, backup_storage = os_files.copy(), free_storage_mb
        current_user, current_pass = new_user, new_pass
        os_files.clear()
        free_storage_mb = 100.00
        print("Account updated. Returning to login...")
        return "logout"

def new_account_screen():
    global current_user, current_pass, os_files, free_storage_mb
    global backup_user, backup_pass, backup_files, backup_storage
    while True:
        print("\n--- New Account Screen ---")
        print("1. Create new account")
        print("2. Recover your account")
        print("3. Back")
        choice = input("> ").strip()
        if choice == "1":
            current_user = input("New username: ").strip()
            current_pass = input("New password: ").strip()
            os_files.clear()
            free_storage_mb = 100.00
            print(f"New account '{current_user}' created.")
            return "home"
        elif choice == "2":
            old_user = input("Old username: ").strip()
            old_pass = input("Old password: ").strip()
            if old_user == backup_user and old_pass == backup_pass:
                current_user, current_pass = backup_user, backup_pass
                os_files, free_storage_mb = backup_files.copy(), backup_storage
                print(f"Welcome back {current_user}! Your data is back!")
                return "home"
            else:
                print("Error code 12, Recovery failed.")
        elif choice == "3":
            return "home"
            
# === INFO / SETTINGS ===
def time_program():
    global free_storage_mb, os_files, current_user, current_pass
    while True:
        print("\n--- Info ---")
        print("Pytxt OS v6.7")
        print("2GB RAM")
        print(f"{free_storage_mb:.2f} MB free")
        print(f"User: {current_user}")
        print("\nOptions: ")
        print("   1. Back")
        print("   2. Reset storage")
        print("   3. Change password")
        print("   4. Log out")
        choice = input("> ").strip()
        if choice == "1":
            return
        elif choice == "2":
            os_files.clear()
            free_storage_mb = 100.00
            print("Storage reset.")
        elif choice == "3":
            current_pass = input("New password: ").strip()
            print("Password updated.")
        elif choice == "4":
            result = logout()
            if result == "logout":
                return "logout"

# === WORD PROCESSOR ===
def word_processor():
    global free_storage_mb, os_files
    if "word" not in active_programs:
        active_programs.append("word")
    while True:
        print("\n--- Word Processor ---")
        print("Options: new, load, list, back")
        choice = input("> ").strip().lower()
        if choice == "new":
            folder = input("Folder name: ").strip()
            if folder not in os_files:
                print("Error code: 13, Folder does not exist.")
                continue
            filename = input("Filename: ").strip()
            print("Type text. ':wq' to save.")
            lines = []
            while True:
                line = input()
                if line == ":wq":
                    break
                lines.append(line)
            content = "\n".join(lines)
            size_mb = len(content.encode("utf-8")) / (1024*1024)
            if size_mb > free_storage_mb:
                print("Error code: 14, Not enough storage.")
            else:
                os_files[folder][filename] = content
                free_storage_mb -= size_mb
                update_recent(f"{folder}/{filename}")
                print(f"Saved '{filename}' in '{folder}'")
        elif choice == "load":
            folder = input("Folder: ").strip()
            filename = input("Filename: ").strip()
            if folder in os_files and filename in os_files[folder]:
                print("\n--- File Content ---")
                print(os_files[folder][filename])
                update_recent(f"{folder}/{filename}")
            else:
                print("Error code: 14A, File not found.")
        elif choice == "list":
            for folder, files in os_files.items():
                print(f"[{folder}]")
                for name in files:
                    print(f"  {name}")
            print(f"Free storage: {free_storage_mb:.2f} MB")
        elif choice == "back":
            return

# === FILE EXPLORER (FLIFO) ===
def move_item():
    global os_files
    src_path = input("Source path (Folder/file): ").strip().split("/")
    dest_path = input("Destination folder path: ").strip().split("/")
    src_parent = os_files
    for part in src_path[:-1]:
        if part in src_parent and is_folder(src_parent[part]):
            src_parent = src_parent[part]
        else:
            print("Error code: 15, Source not found.")
            return
    item_name = src_path[-1]
    if item_name not in src_parent:
        print("Error code: 16, Item not found.")
        return
    item = src_parent.pop(item_name)
    dest_folder = os_files
    for part in dest_path:
        if part in dest_folder and is_folder(dest_folder[part]):
            dest_folder = dest_folder[part]
        else:
            print("Error code: 16A, Destination not found.")
            return
    dest_folder[item_name] = item
    print(f"Moved '{item_name}' into {'/'.join(dest_path)}")

def explore(folder, path="PytextOS"):
    while True:
        print(f"\n--- {path} ---")
        for name, item in folder.items():
            print(f"[{name}]" if is_folder(item) else name)
        print("Options: open <folder>, create <folder>, move, back")
        cmd = input("> ").strip().lower()
        if cmd == "back":
            return
        elif cmd.startswith("open "):
            sub = cmd.split(" ",1)[1]
            if sub in folder and is_folder(folder[sub]):
                explore(folder[sub], path+"/"+sub)
            else:
                print("Error code: 17, Folder not found.")
        elif cmd.startswith("create "):
            newf = cmd.split(" ",1)[1]
            if newf in folder:
                print("Already exists.")
            else:
                folder[newf] = {}
                print(f"Folder '{newf}' created.")
        elif cmd == "move":
            move_item()

def flifo():
    if "flifo" not in active_programs:
        active_programs.append("flifo")
    explore(os_files, "PytextOS")

# === CALCULATOR ===
def calculator():
    if "calculator" not in active_programs:
        active_programs.append("calculator")
    while True:
        print("\n--- Calculator ---")
        print("Options: add, subtract, multiply, divide, back")
        choice = input("> ").strip().lower()
        if choice == "back":
            return
        if choice in ["add","subtract","multiply","divide"]:
            try:
                a = float(input("First number: "))
                b = float(input("Second number: "))
                if choice == "add":
                    print(f"{a}+{b}={a+b}")
                elif choice == "subtract":
                    print(f"{a}-{b}={a-b}")
                elif choice == "multiply":
                    print(f"{a}*{b}={a*b}")
                elif choice == "divide":
                    if b == 0:
                        print("Division by zero not allowed.")
                    else:
                        print(f"{a}/{b}={a/b}")
            except ValueError:
                print("Error code: 18, Invalid input.")

# === CHROME (playful Q&A) ===
def chrome():
    if "chrome" not in active_programs:
        active_programs.append("chrome")
    print("\n--- Chrome Chamber ---")
    print("Ask me anything. Type 'exit' to leave.")
    while True:
        q = input("chrome> ")
        if q.lower() == "exit":
            return
        else:
            print(f"[Chrome Simulation] You asked: {q}")

# === MARIO PAINT COMPOSER ===
def mario_paint_composer():
    if "composer" not in active_programs:
        active_programs.append("composer")
    notes = []
    valid_notes = {
        "C", "C#", "Db", "D", "D#", "Eb", "E", "F", "F#", "Gb",
        "G", "G#", "Ab", "A", "A#", "Bb", "B"
    }
    while True:
        print("\n--- MarioPaintComposer ---")
        print("Options:")
        print("  add    - Add notes (e.g., C# Db F)")
        print("  play   - Play the composition")
        print("  clear  - Clear all notes")
        print("  help   - Show valid notes")
        print("  back   - Return to menu")
        choice = input("> ").strip().lower()

        if choice == "add":
            line = input("Enter your note(s): ").strip()
            entries = line.split()
            added = []
            invalid = []
            for note in entries:
                if note in valid_notes:
                    notes.append(note)
                    added.append(note)
                else:
                    invalid.append(note)
            if added:
                print("Added: " + " ".join(added))
            if invalid:
                print("Invalid: " + " ".join(invalid))
        elif choice == "play":
            if notes:
                print("Playing composition:")
                print("  " + " ".join(notes))
            else:
                print("Error code: 19, No notes to play.")
        elif choice == "clear":
            notes.clear()
            print("Composition cleared.")
        elif choice == "help":
            print("Valid notes:")
            print(", ".join(sorted(valid_notes)))
        elif choice == "back":
            return
        else:
            print("Error code: 20, Unknown option.")
            
# === TASK MANAGER ===
def task_manager():
    global active_programs, os_files, free_storage_mb
    print("\n--- Task Manager ---")
    print("Active programs:")
    if not active_programs:
        print("  (none)")
    else:
        for i, prog in enumerate(active_programs):
            print(f"  {i+1}. {prog}")

    print("\nStorage usage by files:")
    total_used = 0
    def scan(folder, path=""):
        nonlocal total_used
        for name, item in folder.items():
            full_path = f"{path}/{name}" if path else name
            if isinstance(item, str):
                size_mb = len(item.encode("utf-8")) / (1024 * 1024)
                total_used += size_mb
                print(f"  {full_path} - {size_mb:.2f} MB")
            elif isinstance(item, dict):
                scan(item, full_path)
    scan(os_files)
    print(f"\nTotal used: {total_used:.2f} MB")
    print(f"Free: {free_storage_mb:.2f} MB")

    print("\nType 'back' to exit Task Manager.")
    while True:
        cmd = input("taskmgr> ").strip().lower()
        if cmd == "back":
            return
        else:
            print("Error code: 21, Unknown command inside Task Manager.")

# === TERMINAL ===
def terminal():
    print("\n--- Terminal Chamber ---")
    print("Sacred syntax:")
    print("  ru/<program>.pgm       → run program")
    print("  cls/<program>.pgm      → close program")
    print("  inspec/<program>.cmd   → inspect program")
    print("  imhlt/<program>.cmd    → stop inspecting")
    print("  <command>.cmd          → run system command")
    print("Type 'exit' to leave terminal.")

    inspecting = None

    while True:
        cmd = input("terminal> ").strip()

        # === Exit ===
        if cmd == "exit":
            return

        # === Run Programs ===
        elif cmd.startswith("ru/") and cmd.endswith(".pgm"):
            prog = cmd[3:-4].lower()
            if prog == "calc":
                if "calculator" not in active_programs:
                    active_programs.append("calculator")
                calculator()
            elif prog == "word":
                if "word" not in active_programs:
                    active_programs.append("word")
                word_processor()
            elif prog == "flifo":
                if "flifo" not in active_programs:
                    active_programs.append("flifo")
                flifo()
            elif prog == "comp.mpc":
                if "composer" not in active_programs:
                    active_programs.append("composer")
                mario_paint_composer()
            elif prog == "inf-stng":
                if "info" not in active_programs:
                    active_programs.append("info")
                result = time_program()
                if result == "logout":
                    if login():
                        continue
            elif prog == "tskmgr":
                task_manager()
            else:
                print(f"Error code: 22, Unknown program '{prog}'.")

        # === Close Programs ===
        elif cmd.startswith("cls/") and cmd.endswith(".pgm"):
            prog = cmd[4:-4].lower()
            if prog in active_programs:
                active_programs.remove(prog)
                print(f"Closed '{prog}'")
            else:
                print(f"'{prog}' is not currently open.")

        # === Inspect Programs ===
        elif cmd.startswith("inspec/") and cmd.endswith(".cmd"):
            prog = cmd[7:-4].lower()
            if prog in active_programs:
                inspecting = prog
                print(f"Inspecting '{prog}'... Ritual lens activated.")
            else:
                print(f"Error code: 23, Cannot inspect '{prog}' — not currently open.")

        # === Stop Inspecting ===
        elif cmd.startswith("imhlt/") and cmd.endswith(".cmd"):
            prog = cmd[6:-4].lower()
            if inspecting == prog:
                inspecting = None
                print(f"Stopped inspecting '{prog}'.")
            else:
                print(f"'{prog}' is not being inspected.")

        # === System Commands ===
        elif cmd.endswith(".cmd"):
            base = cmd[:-4].lower()
            if base == "help.cmd.assist":
                print("\n--- Ritual Guide: help.cmd.assist ---")
                print("ru/<program>.pgm       → Run a program")
                print("cls/<program>.pgm      → Close a program")
                print("inspec/<program>.cmd   → Inspect a program")
                print("imhlt/<program>.cmd    → Stop inspecting")
                print("help.cmd.assist        → Show this guide")
                print("newaccount.cmd         → Create or recover account")
                print("echochamber.cmd        → Echo ritual")
                print("skyfloat.cmd           → Mirage ritual")
                print("ashenstride.cmd        → Cosmic shell")
            elif base == "newaccount":
                new_account_screen()
            elif base == "echochamber":
                echochamber()
            elif base == "skyfloat":
                skyfloat()
            elif base == "ashenstride":
                ashenstride()
            else:
                print(f"Error code: 23A, Unknown command '{base}'.")
        else:
            # === Dynamic Error Text ===
            if cmd == "":
                print("Error code: 24,  No command received.")
            elif cmd.startswith("ru/") and not cmd.endswith(".pgm"):
                print("Error code: 24A, '.pgm' suffix required.")
            elif cmd.startswith("cls/") and not cmd.endswith(".pgm"):
                print("Error code: 24B, '.pgm' suffix required.")
            elif cmd.startswith("inspec/") and not cmd.endswith(".cmd"):
                print("Error code: 24C, Inspection failed. Use '.cmd' to invoke lens.")
            elif cmd.startswith("imhlt/") and not cmd.endswith(".cmd"):
                print("Error code: 24D, No inspection halted. '.cmd' suffix missing.")
            elif cmd.endswith(".pgm") and not cmd.startswith("ru/") and not cmd.startswith("cls/"):
                print("Errot code: 24E, Unrecognized prefix. Use 'ru/' or 'cls/' to handle programs.")
            elif cmd.endswith(".cmd") and not cmd.startswith("inspec/") and not cmd.startswith("imhlt/"):
                print("Error code: 24F, Unknown command.")
            else:
                print(f"Error code: 24G, '{cmd}' does not exist. Type 'help.cmd.assist' to view all commands.")
                
# === MAIN MENU ===
def main_menu():
    while True:
        print("\n--- PytextOS Main Menu ---")
        print("Options:")
        print("  chrome")
        print("  info")
        print("  flifo")
        print("  composer")
        print("  calc")
        print("  word")
        print("  terminal")
        print("  logout")
        print("  exit")

        pgm = input("> ").strip().lower()

        if pgm == "chrome":
            chrome()
        elif pgm == "info":
            result = time_program()
            if result == "logout":
                return "logout"
        elif pgm == "flifo":
            flifo()
        elif pgm == "composer":
            mario_paint_composer()
        elif pgm == "calc":
            calculator()
        elif pgm == "word":
            word_processor()
        elif pgm == "terminal":
            terminal()
        elif pgm == "logout":
            result = logout()
            if result == "logout":
                return "logout"
        elif pgm == "exit":
            print("Exiting PytextOS...")
            exit()
        else:
            print("Error code: 25, Program does not exist.")

# === OS BOOT ===
def boot():
    while True:
        if login():
            while True:
                result = main_menu()
                if result == "logout":
                    break

# === SECRET PROGRAMS (placeholders) ===
def echochamber():
    print("\n--- Echo Chamber ---")
    print("Type anything. It will echo back until you type 'exit'.")
    while True:
        msg = input("echo> ")
        if msg.lower() == "exit":
            return
        print(f"You said: {msg}")

def skyfloat():
    print("\n--- Skyfloat Phase ---")
    print("Simulating mirage... shimmering horizon... illusion logged.")

def ashenstride():
    print("\n--- Ashenstride Interface ---")
    print("Booting cosmic shell... elemental coordinates aligned.")

# === RUN OS ===
if __name__ == "__main__":
    boot()