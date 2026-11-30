# ----------------------------------------------------------------------------------------------
# S2 · Solució Exercici 1 — Organització i alineació de dades (només .data)
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Solució de l'exercici 1. Organització i alineació de dades
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2x1sol
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

lletra:     .byte 65
estat:      .byte 1
codi:       .byte 7

# Alineem a 4 bytes
.align 2

numeros:    .word 100, 200, 300
resultat:   .word 0
buffer:     .zero 8

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    li a7, 10
    ecall
