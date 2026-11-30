# ----------------------------------------------------------------------------------------------
# Diapositiva 23 — Desplaçaments (offsets) i vista de memòria · addi, auipc, ecall, sw
# Font: CREATOR-V2.pptx · Slide 23: DESPLAÇAMENTS (OFFSETS) I VISTA DE MEMÒRIA
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, sw
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t23
# ----------------------------------------------------------------------------------------------
.data
N1: .word 0        # 0x00200000
N2: .word 0        # 0x00200004 (N1 + 4)
N3: .word 0        # 0x00200008 (N1 + 8)
N4: .zero 4        # 0x0020000C (N1 + 12)
.text
main:
# Opció A: Fer 'la' per a cada variable
li t0, 1
la t1, N1
sw t0, 0(t1)
# Opció B (Més eficient): Reutilitzar t1 amb offset
li t0, 2
sw t0, 4(t1)       # Escriu a N2 (0x200000 + 4)
li t0, -3
sw t0, 8(t1)       # Escriu a N3 (0x200000 + 8)
li t0, 4
sw t0, 12(t1)      # Escriu a N4 (0x200000 + 12)
    li a7, 10
    ecall
