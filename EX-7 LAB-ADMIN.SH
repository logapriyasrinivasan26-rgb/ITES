#!/bin/bash

file_management() {
    while true; do
        echo -e "\n--- FILE MANAGEMENT MENU ---"
        echo "1. Create a new file"
        echo "2. List files in a directory"
        echo "3. Process a file (Word Count & Pattern Search)"
        echo "4. Change file permissions"
        echo "5. Return to Main Menu"
        read -p "Enter your choice [1-5]: " f_choice
        case $f_choice in
            1)
                read -p "Enter filename to create: " fname
                read -p "Enter initial text content: " content
                echo "$content" > "$fname"
                echo "Success: File '$fname' created."
                ;;
            2)
                read -p "Enter directory path (press Enter for current '.'): " dir
                dir=${dir:-.}
                if [ -d "$dir" ]; then
                    echo "Listing contents of $dir:"
                    ls -lh "$dir"
                else
                    echo "Error: Directory does not exist."
                fi
                ;;
            3)
                read -p "Enter filename to process: " fname
                if [ -f "$fname" ]; then
                    echo "File Statistics (Lines | Words | Bytes):"
                    wc "$fname"
                    read -p "Enter keyword to search inside '$fname': " keyword
                    echo "Matching lines:"
                    grep -n "$keyword" "$fname" || echo "No matches found."
                else
                    echo "Error: File '$fname' not found."
                fi
                ;;
            4)
                read -p "Enter filename: " fname
                if [ -e "$fname" ]; then
                    read -p "Enter permission code (e.g., 755 or 644): " perm
                    chmod "$perm" "$fname"
                    echo "Updated permissions for '$fname':"
                    ls -l "$fname"
                else
                    echo "Error: File does not exist."
                fi
                ;;
            5)
                break
                ;;
            *)
                echo "Invalid option. Please try again."
                ;;
        esac
    done
}

user_group_management() {
    if [ "$EUID" -ne 0 ]; then
        echo "Error: User and group management requires root privileges. Run with sudo."
        return
    fi
    while true; do
        echo -e "\n--- USER & GROUP MANAGEMENT MENU ---"
        echo "1. Create a new lab user"
        echo "2. Delete a lab user"
        echo "3. Create a new lab group"
        echo "4. Add user to a group"
        echo "5. Return to Main Menu"
        read -p "Enter your choice [1-5]: " u_choice
        case $u_choice in
            1)
                read -p "Enter new username: " uname
                if id "$uname" &>/dev/null; then
                    echo "Error: User '$uname' already exists."
                else
                    useradd -m "$uname"
                    echo "Success: User '$uname' created with home directory."
                fi
                ;;
            2)
                read -p "Enter username to delete: " uname
                if id "$uname" &>/dev/null; then
                    userdel -r "$uname"
                    echo "Success: User '$uname' and home directory deleted."
                else
                    echo "Error: User '$uname' does not exist."
                fi
                ;;
            3)
                read -p "Enter new group name: " gname
                if getent group "$gname" &>/dev/null; then
                    echo "Error: Group '$gname' already exists."
                else
                    groupadd "$gname"
                    echo "Success: Group '$gname' created."
                fi
                ;;
            4)
                read -p "Enter username: " uname
                read -p "Enter target group name: " gname
                if id "$uname" &>/dev/null && getent group "$gname" &>/dev/null; then
                    usermod -aG "$gname" "$uname"
                    echo "Success: Added '$uname' to group '$gname'."
                    groups "$uname"
                else
                    echo "Error: Verify that both user and group exist."
                fi
                ;;
            5)
                break
                ;;
            *)
                echo "Invalid option. Please try again."
                ;;
        esac
    done
}

while true; do
    echo -e "\n=========================================="
    echo "   ITES LAB "
    echo "=========================================="
    echo "1. File Management Tasks"
    echo "2. User & Group Management Tasks"
    echo "3. Exit"
    read -p "Select an operation [1-3]: " main_choice
    case $main_choice in
        1) file_management ;;
        2) user_group_management ;;
        3) echo "Exiting IT Lab Utility. Goodbye!"; exit 0 ;;
        *) echo "Invalid selection. Enter 1, 2, or 3." ;;
    esac
done
