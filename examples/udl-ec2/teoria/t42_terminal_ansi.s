# ----------------------------------------------------------------------------------------------
# Diapositiva 42 — Control avançat del terminal: seqüències ANSI · addi, auipc, ecall, jalr
# Font: CREATOR-V2.pptx · Slide 42: CONTROL AVANÇAT DEL TERMINAL (SEQÜÈNCIES ANSI)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, jalr
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t42
# ----------------------------------------------------------------------------------------------
# Declaració de la seqüència d'esborrat a .data:
 .data
   # 27=ESC, 91='[', 50='2', 74='J' --> ESC[2J (Esborra pantalla)
   # 27=ESC, 91='[', 72='H', 0='\0' --> ESC[H (Cursor a 0,0)
   clear_ansi: .byte 27, 91, 50, 74, 27, 91, 72, 0
 .text
main:
 # Rutina per netejar la pantalla en qualsevol moment:
 clear_screen:
   la a0, clear_ansi # Carrega l'adreça del vector de bytes
   li a7, 4 # Codi 4: Print String
   ecall # El terminal interpreta els codis ESC!
   jr ra
    li a7, 10
    ecall
