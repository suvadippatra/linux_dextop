#!/bin/bash

echo "Initiating ScholarVault Architecture Deployment..."

echo "Requesting Storage Permissions. Please accept the prompt on your screen."
termux-setup-storage
sleep 5

echo "Updating Host Repositories and Installing Core Subsystems..."
pkg update -y && pkg upgrade -y
pkg install x11-repo termux-x11-nightly proot-distro pulseaudio wget -y

echo "Deploying Debian Container..."
proot-distro install debian

echo "Injecting Boot Animation Script (boot_splash.py)..."
cat << 'EOF' > $PREFIX/var/lib/proot-distro/installed-rootfs/debian/root/boot_splash.py
import tkinter as tk

class BootSplash(tk.Tk):
    def __init__(self):
        super().__init__()
        self.attributes('-fullscreen', True)
        self.configure(bg='black')
        self.canvas = tk.Canvas(self, bg='black', highlightthickness=0)
        self.canvas.pack(fill='both', expand=True)
        self.update_idletasks()
        self.w = self.winfo_width()
        self.h = self.winfo_height()
        
        self.texts = ["Converting Joydip's,", "POCO PAD 5G,", "to a,", "linux desktop."]
        self.colors = ['#000000', '#333333', '#666666', '#999999', '#cccccc', '#ffffff']
        
        # Initiate Phase 1 Sequence
        self.after(0, self.phase_one, 0, 0)

    def phase_one(self, line_idx, color_idx):
        if line_idx < 4:
            y = self.h // 3 + (line_idx * 50)
            tag = f"line_{line_idx}"
            
            if color_idx == 0:
                self.canvas.create_text(self.w // 2, y, text=self.texts[line_idx], font=('Courier', 22, 'bold'), fill=self.colors[0], tags=tag)
            else:
                self.canvas.itemconfig(tag, fill=self.colors[color_idx])
            
            if color_idx < 5:
                self.after(50, self.phase_one, line_idx, color_idx + 1)
            else:
                self.after(750, self.phase_one, line_idx + 1, 0)
        else:
            self.after(0, self.phase_two)

    def phase_two(self):
        # Instantaneous clear at the 4-second boundary
        self.canvas.delete("all")
        
        # Draw Anchor Text
        self.canvas.create_text(self.w // 2 - 70, self.h // 2, text="POCO", font=('Courier', 34, 'bold'), fill='white')
        
        # Draw Flat Desktop Icon
        icon_x = self.w // 2 + 50
        icon_y = self.h // 2
        self.canvas.create_rectangle(icon_x - 30, icon_y - 20, icon_x + 30, icon_y + 15, outline='white', width=3)
        self.canvas.create_line(icon_x, icon_y + 15, icon_x, icon_y + 25, fill='white', width=3)
        self.canvas.create_line(icon_x - 20, icon_y + 25, icon_x + 20, icon_y + 25, fill='white', width=3)
        
        # Draw Black Mask for Horizontal Wipe-Reveal
        self.mask = self.canvas.create_rectangle(icon_x - 35, icon_y - 25, icon_x + 35, icon_y + 30, fill='black', outline='black')
        
        self.reveal_step = 0
        self.animate_reveal()

    def animate_reveal(self):
        if self.reveal_step < 70:
            self.canvas.move(self.mask, 2, 0)
            self.reveal_step += 1
            self.after(30, self.animate_reveal)
        else:
            # Hold final frame then self-destruct to reveal desktop
            self.after(1900, self.destroy)

if __name__ == "__main__":
    app = BootSplash()
    app.mainloop()
EOF

echo "Injecting ScholarVault Python GUI Application..."
cat << 'EOF' > $PREFIX/var/lib/proot-distro/installed-rootfs/debian/root/scholar_suite.py
import tkinter as tk
from tkinter import ttk, filedialog, messagebox
import fitz
import os
import subprocess

class ScholarVaultSuite(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("ScholarVault: Academic & System Utility")
        self.geometry("900x650")
        self.configure_style()
        self.notebook = ttk.Notebook(self)
        self.notebook.pack(expand=True, fill='both', padx=15, pady=15)
        self.init_app_store_tab()
        self.init_pdf_merge_tab()
        self.init_pdf_split_tab()
        self.init_watermark_tab()

    def configure_style(self):
        style = ttk.Style()
        style.theme_use('clam')
        style.configure('TFrame', background='#f4f5f7')
        style.configure('TNotebook', background='#f4f5f7')
        style.configure('TNotebook.Tab', padding=[25, 12], font=('Roboto', 12, 'bold'))
        style.configure('TButton', font=('Roboto', 11), padding=12, background='#0052cc', foreground='white')
        style.map('TButton', background=[('active', '#0047b3')])
        style.configure('Header.TLabel', font=('Roboto', 16, 'bold'), background='#f4f5f7', foreground='#172b4d')
        style.configure('TLabel', font=('Roboto', 11), background='#f4f5f7', foreground='#42526e')

    def init_app_store_tab(self):
        frame = ttk.Frame(self.notebook, style='TFrame')
        self.notebook.add(frame, text='📦 App Manager')
        ttk.Label(frame, text="System Software Repository", style='Header.TLabel').pack(pady=15)
        apps = [("Zathura (Minimal PDF Viewer)", "zathura"), ("Falkon (Lightweight Web Browser)", "falkon"), ("Kiwix (Offline Educational Wiki)", "kiwix"), ("CherryTree (Hierarchical Notes)", "cherrytree")]
        for name, pkg in apps:
            row = ttk.Frame(frame, style='TFrame')
            row.pack(fill='x', padx=50, pady=5)
            ttk.Label(row, text=name, width=40).pack(side=tk.LEFT)
            ttk.Button(row, text="Install", command=lambda p=pkg: self.manage_pkg("install", p)).pack(side=tk.LEFT, padx=5)
            ttk.Button(row, text="Remove", command=lambda p=pkg: self.manage_pkg("remove", p)).pack(side=tk.LEFT, padx=5)

    def manage_pkg(self, action, pkg):
        try:
            subprocess.Popen(["qterminal", "-e", f"apt-get {action} {pkg} -y"])
        except Exception as e:
            messagebox.showerror("System Error", str(e))

    def init_pdf_merge_tab(self):
        frame = ttk.Frame(self.notebook, style='TFrame')
        self.notebook.add(frame, text='📄 Merge PDF')
        ttk.Label(frame, text="Document Consolidation", style='Header.TLabel').pack(pady=15)
        self.merge_listbox = tk.Listbox(frame, width=70, height=10, font=('Roboto', 10))
        self.merge_listbox.pack(pady=10)
        btn_frame = ttk.Frame(frame, style='TFrame')
        btn_frame.pack(pady=10)
        ttk.Button(btn_frame, text="+ Add PDFs", command=self.add_merge_files).grid(row=0, column=0, padx=5)
        ttk.Button(btn_frame, text="Execute Merge & Save", command=self.execute_merge).grid(row=0, column=1, padx=5)

    def add_merge_files(self):
        for f in filedialog.askopenfilenames(filetypes=[("PDF Files", "*.pdf")]): self.merge_listbox.insert(tk.END, f)

    def execute_merge(self):
        files = self.merge_listbox.get(0, tk.END)
        out_path = filedialog.asksaveasfilename(defaultextension=".pdf")
        if not files or not out_path: return
        merged = fitz.open()
        for f in files:
            doc = fitz.open(f)
            merged.insert_pdf(doc)
            doc.close()
        merged.save(out_path)
        merged.close()

    def init_pdf_split_tab(self):
        frame = ttk.Frame(self.notebook, style='TFrame')
        self.notebook.add(frame, text='✂️ Split PDF')
        ttk.Label(frame, text="Page Extraction Engine", style='Header.TLabel').pack(pady=15)
        self.split_file_var = tk.StringVar()
        ttk.Button(frame, text="Select Source PDF", command=lambda: self.split_file_var.set(filedialog.askopenfilename())).pack(pady=5)
        self.split_range_var = tk.StringVar()
        ttk.Entry(frame, textvariable=self.split_range_var, width=40).pack(pady=5)
        ttk.Button(frame, text="Extract to New PDF", command=self.execute_split).pack(pady=20)

    def execute_split(self):
        in_path, page_str = self.split_file_var.get(), self.split_range_var.get()
        out_path = filedialog.asksaveasfilename(defaultextension=".pdf")
        if not in_path or not page_str or not out_path: return
        doc_in, doc_out = fitz.open(in_path), fitz.open()
        for part in page_str.split(','):
            part = part.strip()
            target_pages = range(int(part.split('-')[0]) - 1, int(part.split('-')[1])) if '-' in part else [int(part) - 1]
            for pg in target_pages: doc_out.insert_pdf(doc_in, from_page=pg, to_page=pg)
        doc_out.save(out_path)
        doc_out.close()

    def init_watermark_tab(self):
        frame = ttk.Frame(self.notebook, style='TFrame')
        self.notebook.add(frame, text='🛡️ Watermarks')
        ttk.Label(frame, text="Neutralize Elements", style='Header.TLabel').pack(pady=15)
        self.wm_file_var = tk.StringVar()
        ttk.Button(frame, text="Select Target PDF", command=lambda: self.wm_file_var.set(filedialog.askopenfilename())).pack(pady=5)
        ttk.Button(frame, text="Scrub Annotations", command=self.remove_watermark).pack(pady=10)

    def remove_watermark(self):
        in_path = self.wm_file_var.get()
        out_path = filedialog.asksaveasfilename(defaultextension=".pdf")
        if not in_path or not out_path: return
        doc = fitz.open(in_path)
        for page in doc:
            for annot in page.annots(): page.delete_annot(annot)
        doc.save(out_path, garbage=4, deflate=True)
        doc.close()

if __name__ == "__main__":
    app = ScholarVaultSuite()
    app.mainloop()
EOF

echo "Executing Non-Interactive Desktop Installation within Debian..."
proot-distro login debian --shared-tmp -- env DEBIAN_FRONTEND=noninteractive bash -c "apt update && apt upgrade -y && apt install --no-install-recommends lxqt-core pcmanfm-qt picom plank fonts-roboto python3 python3-tk python3-pil python3-numpy python3-matplotlib qterminal python3-fitz -y && echo 'export MOZ_USE_XINPUT2=1' >> /root/.bashrc && echo 'export QT_AUTO_SCREEN_SCALE_FACTOR=1' >> /root/.bashrc"

echo "Constructing Automated Boot Sequence..."
cat << 'EOF' > ~/start_desktop.sh
#!/bin/bash
am start -n com.termux.x11/com.termux.x11.MainActivity
sleep 1
termux-x11 :0 &
sleep 2
proot-distro login debian --shared-tmp -- bash -c "export DISPLAY=:0 && picom -b && plank & python3 /root/boot_splash.py & startlxqt"
EOF

chmod +x ~/start_desktop.sh
echo "alias joy='~/start_desktop.sh'" >> ~/.bashrc
source ~/.bashrc

echo "Deployment Complete. Type 'joy' to trigger the boot sequence."
