# ----------------------------------------------------------------------------------------------
# S2 · Exemple 4 — Accés i modificació d'elements de vectors
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 4. Accés i modificació d’elements de vectors
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, ecall, lbu, lw, sb, sw
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e4
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

# Vector de 3 caràcters ASCII (3 bytes)
lletres: .byte 65, 66, 67

# Alineem la següent dada a 4 bytes
.align 2

# Vector de 4 enters de 32 bits
numeros: .word 10, 20, 30, 0

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Carreguem l'adreça del vector lletres
    la t0, lletres

    # Llegim el segon caràcter
    lbu t1, 1(t0)       # t1 = 66 ('B')

    # Modifiquem el tercer caràcter
    li t2, 90           # ASCII de 'Z'
    sb t2, 2(t0)        # lletres[2] = 'Z'

    # Carreguem l'adreça del vector numeros
    la t3, numeros

    # Llegim el primer i el tercer element
    lw t4, 0(t3)        # t4 = 10
    lw t5, 8(t3)        # t5 = 30

    # Calculem la suma
    add t6, t4, t5      # t6 = 40

    # Desem el resultat al quart element
    sw t6, 12(t3)       # numeros[3] = 40

    # Finalitzem el programa
    li a7, 10
    ecall
