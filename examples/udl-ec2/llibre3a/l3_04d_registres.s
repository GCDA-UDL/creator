# ----------------------------------------------------------------------------------------------
# Llibre §3.4 (d) — Operacions amb registres i immediats · addi, ecall
# Font: LlibreVersio4 · 3.4. Operacions amb registres i immediats · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_04d
# ----------------------------------------------------------------------------------------------
.text
main:
    li a0, -5       # Carrega un -5
    mv a1, a0       # Copia el valor cap a a1
    li a7, 10
    ecall
