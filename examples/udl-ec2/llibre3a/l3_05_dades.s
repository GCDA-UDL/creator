# ----------------------------------------------------------------------------------------------
# Llibre §3.5 — Declaració i organització de dades (només .data: mireu Memory)
# Font: LlibreVersio4 · 3.5. Declaració i organització de dades · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_05
# ----------------------------------------------------------------------------------------------
.data

# 1. Alineem a 4 bytes (22) per guardar un número de 32 bits

.align 2
puntuacio: .word 0x00001024       # Variable de 32 bits

# 2. Vector de 3 bytes (no requereix alineació especial, 1 byte
# = 20)
coordenades: .byte 12, 34, 56     # 3 bytes consecutius a la
# memòria

# 3. Cadena de text terminada en nul. Ocupa 6 bytes ("Error" = 5
# + \0 = 1)

msg_err: .string "Error"

# 4. Búfer de recepció net per a futures lectures del teclat

.align 2
buffer_teclat: .zero 32           # 32 bytes consecutius plens
# de 0x00
.text
main:

    li a7, 10
    ecall
