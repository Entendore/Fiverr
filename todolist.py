import tkinter as tk
from tkinter import messagebox

class TodoApp:
    def __init__(self, root):
        self.root = root
        self.root.title("To-Do List")
        self.root.geometry("300x400")

        self.tasks_listbox = tk.Listbox(self.root, height=15, width=40)
        self.tasks_listbox.pack(pady=10)

        self.task_entry = tk.Entry(self.root, width=25)
        self.task_entry.pack(pady=5)

        self.add_button = tk.Button(self.root, text="Add Task", width=15, command=self.add_task)
        self.add_button.pack(pady=5)

        self.remove_button = tk.Button(self.root, text="Remove Task", width=15, command=self.remove_task)
        self.remove_button.pack(pady=5)

    def add_task(self):
        task = self.task_entry.get()
        if task:
            self.tasks_listbox.insert(tk.END, task)
            self.task_entry.delete(0, tk.END)
        else:
            messagebox.showwarning("Input Error", "Please enter a task.")

    def remove_task(self):
        selected = self.tasks_listbox.curselection()
        if selected:
            self.tasks_listbox.delete(selected)
        else:
            messagebox.showwarning("Selection Error", "Please select a task to delete.")


def main():
    root = tk.Tk()
    app = TodoApp(root)
    root.mainloop()

if __name__ == "__main__":
    main()
