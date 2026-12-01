# ----------------------------------------------------------------------------------------------
# Llibre §3.4 (e) — Operacions amb registres i immediats · add, addi, ecall
# Font: LlibreVersio4 · 3.4. Operacions amb registres i immediats · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_04e
# ----------------------------------------------------------------------------------------------
.text
main:
# A la pestanya 'Simulator' (Loaded Instructions), això és el
# que executa l'ALU.
# RISC-V explota el registre físic x0 (connectat a zero) per
# resoldre-ho.

    addi a0, x0, -5 # Suma -5 al zero i ho guarda a a0
    add a1, a0, x0  # Suma a0 amb zero i ho guarda a a1
    li a7, 10
    ecall
