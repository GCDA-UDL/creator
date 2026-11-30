# ----------------------------------------------------------------------------------------------
# Diapositiva 16 — Operar amb float (.s) i double (.d): flw, fmul.s, ecall 2
# Font: CREATOR-V2.pptx · Slide 16: OPERAR AMB FLOAT (.S) I DOUBLE (.D)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t16
# ----------------------------------------------------------------------------------------------
.data
   pi: .float 3.14159
   radi: .float 2.5
   prec: .double 3.0e21
.text
main:
   la t0, pi
   flw ft0, 0(t0)
   flw ft1, 4(t0)
   fmul.s ft2, ft1, ft1
   fmul.s fa0, ft0, ft2
   li a7, 2
   ecall
   li a7, 10
   ecall
