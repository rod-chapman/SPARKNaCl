--  Regression test for issue #41: Open must reject a signature whose
--  second half S is not less than L, the order of the base point.
--  See RFC 8032 section 5.1.7 step 1.
with SPARKNaCl;       use SPARKNaCl;
with SPARKNaCl.Debug; use SPARKNaCl.Debug;
with SPARKNaCl.Sign;  use SPARKNaCl.Sign;
with Ada.Text_IO;     use Ada.Text_IO;
with Interfaces;      use Interfaces;
procedure Sign2
is
   --  Secret key from RFC 8032 section 7.1, TEST 1
   Raw_SK : constant Bytes_32 :=
     (16#9d#, 16#61#, 16#b1#, 16#9d#, 16#ef#, 16#fd#, 16#5a#, 16#60#,
      16#ba#, 16#84#, 16#4a#, 16#f4#, 16#92#, 16#ec#, 16#2c#, 16#c4#,
      16#44#, 16#49#, 16#c5#, 16#69#, 16#7b#, 16#32#, 16#69#, 16#19#,
      16#70#, 16#3b#, 16#ac#, 16#03#, 16#1c#, 16#ae#, 16#7f#, 16#60#);

   --  L = 2**252 + 16#14def9dea2f79cd65812631a5cf5d3ed#, little-endian
   L : constant Bytes_32 :=
     (16#ed#, 16#d3#, 16#f5#, 16#5c#, 16#1a#, 16#63#, 16#12#, 16#58#,
      16#d6#, 16#9c#, 16#f7#, 16#a2#, 16#de#, 16#f9#, 16#de#, 16#14#,
      16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#00#,
      16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#10#);

   M : constant Byte_Seq (0 .. 7) := (others => 16#aa#);

   PK    : Signing_PK;
   SK    : Signing_SK;
   SM    : Byte_Seq (0 .. 71);
   M2    : Byte_Seq (0 .. 71);
   ML    : I32;
   S     : Boolean;
   Carry : Unsigned_16 := 0;
begin
   Keypair (Raw_SK, PK, SK);
   SPARKNaCl.Sign.Sign (SM, M, SK);

   Open (M2, S, ML, SM, PK);
   Put_Line ("Original S: Status is " & Img (S) & ", ML is" & ML'Img);

   --  Replace S by S + L. This cannot overflow 32 bytes, since
   --  S < L < 2**253.
   for I in Index_32 loop
      Carry := Unsigned_16 (SM (32 + I)) + Unsigned_16 (L (I)) + Carry;
      SM (32 + I) := Byte (Carry mod 256);
      Carry := Carry / 256;
   end loop;

   Open (M2, S, ML, SM, PK);
   Put_Line ("S + L:      Status is " & Img (S) & ", ML is" & ML'Img);
end Sign2;
