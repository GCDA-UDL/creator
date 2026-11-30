# ----------------------------------------------------------------------------------------------
# S3 · Solució Exercici 4 — Recorregut i modificació d'una cadena de text
# Font: Sessió Pràctiques 3 · Exercici 4. Recorregut i modificació d'una cadena de text · Solució de l'exercici 4. Recorregut i modificació d'un vector d'enters
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, bne, ecall, lbu, sb
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3x4sol
# ----------------------------------------------------------------------------------------------
.data
text: .asciz "casa blanca"

.text
main:
    la   t0, text           # t0 = punter a la cadena
    li   t1, 97             # t1 = ASCII de 'a'
    li   t2, 65             # t2 = ASCII de 'A'

loop:
    lbu  t3, 0(t0)          # Llegeix 1 byte
    beq  t3, zero, end      # Si és '\0', hem acabat

    bne  t3, t1, seguent    # Si no és 'a', no modifiquem

    sb   t2, 0(t0)          # Substitueix 'a' per 'A'

seguent:
    addi t0, t0, 1          # Avança el punter (+1 byte)
    j    loop

end:
    la   a0, text           # Adreça de la cadena modificada
    li   a7, 4              # Print string
    ecall

    li   a7, 10
    ecall
