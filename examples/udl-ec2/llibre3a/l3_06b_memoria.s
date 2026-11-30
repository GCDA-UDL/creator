# ----------------------------------------------------------------------------------------------
# Llibre §3.6 (b) — Accés a memòria · addi, auipc, ecall, lw, sw
# Font: LlibreVersio4 · 3.6. Accés a memòria · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, sw
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_06b
# ----------------------------------------------------------------------------------------------
.data
.align 2
comptador: .word 5

.text
main:

    # 1. Càrrega

    la a0, comptador     # Resolem on és la variable a la memòria
    lw t0, 0(a0)           # Portem el valor '5' a l'interior (t0)

    # 2. Modificació matemàtica a l'ALU

    addi t0, t0, 1       # Incrementem el valor: 5 + 1 = 6

    # 3. Emmagatzematge
    sw t0, 0(a0)      # Sobreescrivim el 5 amb el 6 a la
# memòria principal
    li a7, 10
    ecall
