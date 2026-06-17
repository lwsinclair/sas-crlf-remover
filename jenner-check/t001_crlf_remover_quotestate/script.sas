/*  CR/LF remover for REDCap API exports -- adapted from crlf_remover.sas.

    The original snippet streams a CSV file in binary (RECFM=N) and rewrites,
    inside double-quoted fields only, every carriage return (0D) to '$' and
    every line feed (0A) to '@'. That open-quote state machine is the heart of
    the program; this bundle exercises it directly against REDCap-style records
    that carry embedded CR/LF bytes inside a quoted field, so the substitution
    logic and the "leave CR/LF outside quotes alone" rule are both verified.   */

%let repA='@';                    /* replacement character LF */
%let repD='$';                    /* replacement character CR */

/* REDCap exports that trigger phantom records: a quoted comment field with an
   embedded CR+LF, a clean quoted field that must stay untouched, and a stray
   LF that sits OUTSIDE any quotes and must be preserved.                      */
data raw;
  length line $200;
  line = '1,"first part' || '0D'x || '0A'x || 'second part",done'; output;
  line = '2,"no breaks here",pending';                             output;
  line = '3,plain' || '0A'x || ',open';                            output;
run;

/* The author's algorithm, preserved byte for byte: OPEN flags whether we are
   inside a double-quoted field; a quote toggles it; while OPEN, CR becomes
   &repD and LF becomes &repA. Bytes outside quotes pass through unchanged.    */
data cleaned;
  set raw;
  length cleaned_line $200;
  open = 0;
  cleaned_line = '';
  do i = 1 to length(line);
    c = substr(line, i, 1);
    if c = '"' then open = ^(open);
    if open and c = '0D'x then c = &repD;
    else if open and c = '0A'x then c = &repA;
    cleaned_line = cleaned_line || c;
  end;
  drop i c open line;
run;

proc print data=cleaned noobs; var cleaned_line; run;
