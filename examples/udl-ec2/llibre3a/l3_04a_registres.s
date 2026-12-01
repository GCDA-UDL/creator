# ----------------------------------------------------------------------------------------------
# Llibre §3.4 (a) — Operacions amb registres i immediats · addi, auipc, ecall, lui, sw
# Font: LlibreVersio4 · 3.4. Operacions amb registres i immediats · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lui, sw
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_04a
# ----------------------------------------------------------------------------------------------
.data
.align 2
puntuacio_maxima: .word 0

.text

main:
       # Volem actualitzar la variable a 2048 punts
        la t0, puntuacio_maxima      # Carreguem l'adreça física
# de la variable
        li t1, 2048                  # Carreguem el nou rècord al
# registre t1
        sw t1, 0(t0)                 # Emmagatzemem la dada de t1
# cap a la memòria
    li a7, 10
    ecall
