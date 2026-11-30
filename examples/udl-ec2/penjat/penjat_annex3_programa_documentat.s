# ----------------------------------------------------------------------------------------------
# Penjat · Annex 3 — Exemple d'estructuració i documentació d'un programa RISC-V
# Font: Enunciat Pràctica 2 - Projecte Joc del Penjat · Pràctica 2: Projecte Joc del Penjat · Exemple d'estructuració i documentació d'un programa RISC-V
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, div, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-penjat» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-penjat&example=pj_a3
# ----------------------------------------------------------------------------------------------
# ==========================================================
# Programa: Càlcul de la mitjana d'un vector
# Descripció: Calcula la mitjana entera dels elements
#             d'un vector emmagatzemat a memòria.
# ==========================================================

.data
vector_dades: .word 10, 20, 30, 40
mida_vector:  .word 4

.text
.globl main

# ==========================================================
# PROGRAMA PRINCIPAL
# ==========================================================

main:
    # Preparació dels arguments
    la   a0, vector_dades    # a0 = adreça base del vector
    la   t0, mida_vector
    lw   a1, 0(t0)           # a1 = nombre d'elements

    # Crida a la subrutina
    jal  ra, calcular_mitjana

    # a0 = 25 (mitjana entera del vector)

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================================
# SUBRUTINA: calcular_mitjana
# Descripció: Calcula la mitjana entera d'un vector.
# Entrada:
#   a0 = adreça base del vector
#   a1 = nombre d'elements (superior a zero)
# Sortida:
#   a0 = mitjana entera dels elements
# ==========================================================

calcular_mitjana:
    # Reserva d'espai a la pila i desament de registres
    addi sp, sp, -16         # Reserva 16 bytes a la pila
    sw   ra, 12(sp)          # Desa l'adreça de retorn
    sw   s0, 8(sp)           # Desa el valor original de s0

    # Inicialització
    li   s0, 0               # Acumulador de la suma
    mv   t0, a0              # Punter al primer element
    mv   t1, a1              # Elements pendents

bucle_suma:
    beq  t1, zero, fi_suma   # Si no queden elements, acabem

    lw   t2, 0(t0)           # Llegeix l'element actual
    add  s0, s0, t2          # Acumula el valor llegit
    addi t0, t0, 4           # Avança el punter (+4 bytes)
    addi t1, t1, -1          # Decrementa els elements pendents
    j    bucle_suma          # Repeteix el bucle

fi_suma:
    # Càlcul de la mitjana
    div  a0, s0, a1          # a0 = suma / nombre d'elements

    # Restauració de registres i alliberament de la pila
    lw   s0, 8(sp)           # Recupera el valor original de s0
    lw   ra, 12(sp)          # Recupera l'adreça de retorn
    addi sp, sp, 16         # Allibera els 16 bytes reservats

    ret                      # Retorna al programa principal
