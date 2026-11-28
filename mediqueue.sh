
#!/bin/bash

# MediQueue - Smart Hospital Queue Management System

count=0
next_id=1

# ---------- Register Patient ----------

register_patient() {

    echo ""
    echo "===== Patient Registration ====="
    echo "Enter 0 at any input to return to Main Menu."

    while true
    do
        read -p "Enter patient name: " name

        if [ "$name" == "0" ]; then
            echo "Returning to Main Menu..."
            return
        elif [ -z "$name" ]; then
            echo "Error: Name cannot be empty! Try again or enter 0 for Main Menu."
            continue
        else
            break
        fi
    done

    while true
    do
        read -p "Enter patient age: " age

        if [ "$age" == "0" ]; then
            echo "Returning to Main Menu..."
            return
        elif [ -z "$age" ]; then
            echo "Error: Age cannot be empty! Try again or enter 0 for Main Menu."
            continue
        elif [[ ! "$age" =~ ^[0-9]+$ ]]; then
            echo "Error: Enter numbers only! Try again or enter 0 for Main Menu."
            continue
        elif [ "$age" -lt 1 ] || [ "$age" -gt 120 ]; then
            echo "Error: Enter age between 1 and 120! Try again or enter 0 for Main Menu."
            continue
        else
            break
        fi
    done

    while true
    do
        read -p "Enter health problem: " problem

        if [ "$problem" == "0" ]; then
            echo "Returning to Main Menu..."
            return
        elif [ -z "$problem" ]; then
            echo "Error: Problem cannot be empty! Try again or enter 0 for Main Menu."
            continue
        else
            break
        fi
    done

    echo ""
    echo "Select Priority:"
    echo "1. Critical"
    echo "2. Medium"
    echo "3. Low"

    while true
    do
        read -p "Enter priority: " choice

        case $choice in
            0)
                echo "Returning to Main Menu..."
                return
                ;;
            1) priority=1; break ;;
            2) priority=2; break ;;
            3) priority=3; break ;;
            *)
                echo "Error: Select 1, 2 or 3! Try again or enter 0 for Main Menu."
                continue
                ;;
        esac
    done

    if [ "$next_id" -lt 10 ]; then
        id="P00$next_id"
    elif [ "$next_id" -lt 100 ]; then
        id="P0$next_id"
    else
        id="P$next_id"
    fi

    ids[$count]=$id
    names[$count]=$name
    ages[$count]=$age
    problems[$count]=$problem
    priorities[$count]=$priority
    statuses[$count]="Waiting"

    count=$((count + 1))
    next_id=$((next_id + 1))

    echo ""
    echo "Patient registered successfully!"
    echo "Patient ID: $id"
}

# ---------- View Waiting Queue ----------

view_queue() {

    echo ""
    echo "===== Waiting Queue ====="

    waiting=0

    for ((i=0; i<count; i++))
    do
        if [ "${statuses[$i]}" == "Waiting" ]; then
            waiting=$((waiting + 1))
        fi
    done

    if [ "$waiting" -eq 0 ]; then
        echo "No patients are waiting!"
        return
    fi

    echo "ID       Name       Age      Priority"
    echo "--------------------------------------"

    for p in 1 2 3
    do
        for ((i=0; i<count; i++))
        do
            if [ "${statuses[$i]}" == "Waiting" ] && [ "${priorities[$i]}" -eq "$p" ]; then

                case $p in
                    1) priority_name="Critical" ;;
                    2) priority_name="Medium" ;;
                    3) priority_name="Low" ;;
                esac

                echo "${ids[$i]}   ${names[$i]}   ${ages[$i]}   $priority_name"
            fi
        done
    done

    echo ""
    echo "Waiting patients: $waiting"
    echo "Total registered patients: $count"
}

# ---------- Call Next Patient ----------

call_next() {

    echo ""
    echo "===== Call Next Patient ====="

    selected=-1
    highest=4

    for ((i=0; i<count; i++))
    do
        if [ "${statuses[$i]}" == "Waiting" ]; then

            if [ "${priorities[$i]}" -lt "$highest" ]; then
                highest=${priorities[$i]}
                selected=$i
            fi

        fi
    done

    if [ "$selected" -eq -1 ]; then
        echo "No patients are waiting!"
        return
    fi

    echo ""
    echo "Now Serving:"
    echo "Patient ID: ${ids[$selected]}"
    echo "Name: ${names[$selected]}"
    echo "Age: ${ages[$selected]}"
    echo "Problem: ${problems[$selected]}"

    case ${priorities[$selected]} in
        1) echo "Priority: Critical" ;;
        2) echo "Priority: Medium" ;;
        3) echo "Priority: Low" ;;
    esac

    statuses[$selected]="Completed"

    echo "Patient successfully completed!"
}

# ---------- Search Patient ----------

search_patient() {

    echo ""

    if [ "$count" -eq 0 ]; then
        echo "No patient records available!"
        return
    fi

    echo "Enter 0 to return to Main Menu."

    while true
    do
        read -p "Enter Patient ID: " search_id

        if [ "$search_id" == "0" ]; then
            echo "Returning to Main Menu..."
            return
        elif [ -z "$search_id" ]; then
            echo "Error: Patient ID cannot be empty! Try again or enter 0 for Main Menu."
            continue
        fi

        found=0

        for ((i=0; i<count; i++))
        do
            if [ "${ids[$i]}" == "$search_id" ]; then

                echo ""
                echo "===== Patient Found ====="
                echo "Patient ID: ${ids[$i]}"
                echo "Name: ${names[$i]}"
                echo "Age: ${ages[$i]}"
                echo "Problem: ${problems[$i]}"

                case ${priorities[$i]} in
                    1) echo "Priority: Critical" ;;
                    2) echo "Priority: Medium" ;;
                    3) echo "Priority: Low" ;;
                esac

                echo "Status: ${statuses[$i]}"

                found=1
                break
            fi
        done

        if [ "$found" -eq 1 ]; then
            break
        else
            echo "Error: Patient not found! Try again or enter 0 for Main Menu."
        fi
    done
}

# ---------- Welcome Screen ----------

clear

echo "=========================================="
echo " MediQueue - Smart Hospital Queue Management System"
echo "=========================================="
echo ""
read -p "Press Enter to start..."

# ---------- Main Menu ----------

while true
do
    clear

    echo "================================"
    echo "       MediQueue Management"
    echo "================================"
    echo "Date: $(date '+%d-%m-%Y')"
    echo ""
    echo "1. Register Patient"
    echo "2. View Waiting Queue"
    echo "3. Call Next Patient"
    echo "4. Search Patient"
    echo "5. Exit"
    echo "================================"

    # Validate Menu Choice
    while true
    do
        read -p "Enter your choice: " option

        case $option in
            1|2|3|4|5)
                break
                ;;
            *)
                echo "Error: Invalid choice! Select 1-5."
                ;;
        esac
    done

    case $option in
        1) register_patient ;;
        2) view_queue ;;
        3) call_next ;;
        4) search_patient ;;
        5)
            echo "Thank you for using MediQueue!"
            break
            ;;
    esac

    echo ""
    read -p "Press Enter to continue..."
done
