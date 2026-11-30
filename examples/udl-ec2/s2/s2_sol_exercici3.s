# ----------------------------------------------------------------------------------------------
# S2 · Solució Exercici 3 — Lectura, processament i escriptura de dades per consola [teclat]
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Solució de l'exercici 3. Lectura, processament i escriptura per consola
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, ecall, lw, sw
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2x3sol
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

missatge1:  .asciz "Introdueix el primer nombre: "
missatge2:  .asciz "Introdueix el segon nombre: "
missatge3:  .asciz "El resultat de la suma es: "

.align 2
numero1:    .word 0
numero2:    .word 0
resultat:   .word 0

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Mostrem el primer missatge
    la a0, missatge1
    li a7, 4
    ecall

    # Llegim el primer nombre
    li a7, 5
    ecall

    # Desem el primer nombre a memòria
    la t0, numero1
    sw a0, 0(t0)

    # Mostrem el segon missatge
    la a0, missatge2
    li a7, 4
    ecall

    # Llegim el segon nombre
    li a7, 5
    ecall

    # Desem el segon nombre a memòria
    la t0, numero2
    sw a0, 0(t0)

    # Recuperem els dos nombres
    la t0, numero1
    lw t1, 0(t0)

    la t0, numero2
    lw t2, 0(t0)

    # Calculem la suma
    add t3, t1, t2

    # Desem el resultat a memòria
    la t0, resultat
    sw t3, 0(t0)

    # Mostrem el missatge del resultat
    la a0, missatge3
    li a7, 4
    ecall

    # Recuperem el resultat de memòria
    la t0, resultat
    lw a0, 0(t0)

    # Mostrem el resultat per consola
    li a7, 1
    ecall

    # Finalitzem el programa
    li a7, 10
    ecall
