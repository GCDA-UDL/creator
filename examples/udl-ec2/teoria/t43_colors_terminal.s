# ----------------------------------------------------------------------------------------------
# Diapositiva 43 — Pintar caràcters amb colors al terminal · addi, auipc, ecall
# Font: CREATOR-V2.pptx · Slide 43: PINTAR CARÀCTERS AMB COLORS AL TERMINAL
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t43
# ----------------------------------------------------------------------------------------------
.data
   # Format ANSI: ESC(27) + '['(91) + Codi Color + 'm'(109) + 0
col_brown: .byte 27, 91, 51, 51, 109, 0  # ESC[33m (51='3', 51='3')
   col_red: .byte 27, 91, 51, 49, 109, 0    # ESC[31m (51='3', 49='1')
   col_blue: .byte 27, 91, 51, 52, 109, 0   # ESC[34m (51='3', 52='4')
   col_green: .byte 27, 91, 51, 50, 109, 0  # ESC[32m (51='3', 50='2')
   col_reset: .byte 27, 91, 48, 109, 0      # ESC[0m (48='0' Reset)
 .text
main:
   # Exemple: Imprimir un caràcter 'O' en color vermell i fer reset
   la a0, col_red
   li a7, 4
   ecall                      # 1. Activa el pinzell vermell
   li a0, 'O'
   li a7, 11
   ecall                      # 2. Imprimeix la 'O' (surt vermella)
   la a0, col_reset
   li a7, 4
   ecall                      # 3. Torna al color per defecte
    li a7, 10
    ecall
