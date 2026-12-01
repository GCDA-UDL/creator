# ----------------------------------------------------------------------------------------------
# S2 · Exemple 1 — Declaració i organització de dades a memòria (només .data: mireu Memory)
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 1. Declaració i organització de dades a memòria
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e1
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

# Variable de 32 bits (4 bytes)
.align 2
numero:     .word 0x11223344

# Variable de 16 bits (2 bytes)
mitja:      .half 1000

# Variable de 8 bits (1 byte)
estat:      .byte 1

# Caracter ASCII (1 byte)
lletra:     .byte 65

# Cadena de text acabada en \0
missatge:   .string "GEI"

# Vector de 4 enters de 32 bits
.align 2
vector:     .word 10, 20, 30, 40

# Reserva de 8 bytes inicialitzats a zero
buffer:     .zero 8

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Finalitzem el programa
    li a7, 10
    ecall
