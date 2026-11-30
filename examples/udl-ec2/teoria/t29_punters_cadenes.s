# ----------------------------------------------------------------------------------------------
# Diapositiva 29 — Aritmètica de punters (I): cadenes de text · addi, auipc, beq, ecall, lbu, sb
# Font: CREATOR-V2.pptx · Slide 29: ARITMÈTICA DE PUNTERS (I): CADENES DE TEXT
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, ecall, lbu, sb
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t29
# ----------------------------------------------------------------------------------------------
# Copiar string1 dins de string2 caràcter a caràcter
.data
string1: .string "Hola mon"
string2: .zero 32
.text
main:
la   t0, string1       # t0 = punter lectura (origen)
la   t1, string2       # t1 = punter escriptura (destí)
loop:
lbu  t2, 0(t0)         # Llegeix 1 byte (sense signe)
beq  t2, zero, end     # Si és '\0' (0x00), hem acabat
sb   t2, 0(t1)         # Copia el byte a string2
addi t0, t0, 1         # Avança punter origen (+1 byte)
addi t1, t1, 1         # Avança punter destí  (+1 byte)
j    loop
end:
sb   zero, 0(t1)       # Opcional: tanca string2 amb '\0'
    li a7, 10
    ecall
