# ----------------------------------------------------------------------------------------------
# Diapositiva 24 — Comunicació amb l'usuari (ecall bàsic) · addi, auipc, ecall
# Font: CREATOR-V2.pptx · Slide 24: 1COMUNICACIÓ AMB L'USUARI (ECALL BÀSIC)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t24
# ----------------------------------------------------------------------------------------------
.data
msg: .string "El resultat és: "
.text
main:
# 1. Imprimir una cadena (Codi a7 = 4)
la a0, msg        # a0 = adreça de l'string
li a7, 4
ecall
# 2. Imprimir un enter (Codi a7 = 1)
li a0, 42         # a0 = valor enter a mostrar
li a7, 1
ecall
# 3. Imprimir un salt de línia (Codi a7 = 11)
li a0, '\n'       # a0 = caràcter ASCII
li a7, 11
ecall
    li a7, 10
    ecall
