#!/bin/bash
# Olarila Calculator - Scientific calculator

CONFIG_DIR="$HOME/.config/olarila/calculator"

if command -v qalculate-gtk &> /dev/null; then
    exec qalculate-gtk "$@"
elif command -v gnome-calculator &> /dev/null; then
    exec gnome-calculator "$@"
elif command -v kcalc &> /dev/null; then
    exec kcalc "$@"
elif command -v xcalc &> /dev/null; then
    exec xcalc "$@"
else
    # Python-based fallback calculator
    python3 -c "
import sys
try:
    from PyQt5.QtWidgets import *
    from PyQt5.QtCore import *
    from PyQt5.QtGui import *
except ImportError:
    try:
        import tkinter as tk
        from tkinter import ttk
    except ImportError:
        print('No calculator backend found.')
        print('Install: olarila-appstore install calculator')
        sys.exit(1)

# Tkinter fallback calculator
class Calculator:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title('Olarila Calculator')
        self.root.geometry('300x400')
        self.root.configure(bg='#1a1a2e')
        
        self.expression = ''
        self.result_var = tk.StringVar()
        
        entry = ttk.Entry(self.root, textvariable=self.result_var, font=('Inter', 20))
        entry.grid(row=0, column=0, columnspan=4, padx=10, pady=10, sticky='nsew')
        
        buttons = [
            '7', '8', '9', '/',
            '4', '5', '6', '*',
            '1', '2', '3', '-',
            '0', '.', '=', '+',
            'C', '(', ')', '^'
        ]
        
        for i, btn in enumerate(buttons):
            r, c = i // 4 + 1, i % 4
            tk.Button(self.root, text=btn, font=('Inter', 14),
                     bg='#16213e', fg='white',
                     command=lambda x=btn: self.click(x)).grid(
                         row=r, column=c, padx=2, pady=2, sticky='nsew')
        
        for i in range(5): self.root.grid_rowconfigure(i, weight=1)
        for i in range(4): self.root.grid_columnconfigure(i, weight=1)
        
    def click(self, key):
        if key == 'C':
            self.expression = ''
        elif key == '=':
            try:
                self.expression = str(eval(self.expression.replace('^', '**')))
            except:
                self.expression = 'Error'
        else:
            self.expression += key
        self.result_var.set(self.expression)
    
    def run(self):
        self.root.mainloop()

Calculator().run()
"
fi
