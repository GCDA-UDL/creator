# ----------------------------------------------------------------------------------------------
# Llibre §3.4 (c) — Operacions amb registres i immediats · addi, ecall, lui
# Font: LlibreVersio4 · 3.4. Operacions amb registres i immediats · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall, lui
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_04c
# ----------------------------------------------------------------------------------------------
.text
main:
        # Cas A: Constant petita (cap perfectament en 12 bits)
        # L'assemblador ho tradueix fàcilment amb un simple 'addi'

li t0, 42

        # Cas B: Constant gran de 32 bits (com un mapa de bits o
# una adreça)
        # L'assemblador generarà dues instruccions maquinari sota
# el capó: un 'lui' per col·locar la part alta, seguit
# d'un 'addi' per la part baixa.

li t1, 0x12345678

# L'assemblador genera internament dues instruccions de
# maquinari:
#    1. 'lui' per carregar la part alta (els 20 bits
#    superiors):
#       lui t1, 0x12345
#    2. 'addi' per afegir la part baixa (els 12 bits
#    restants):
#       addi t1, t1, 0x678
    li a7, 10
    ecall
