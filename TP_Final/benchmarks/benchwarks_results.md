Compiling C programs...
  compiled collatz
  compiled collatz_sequence
  compiled counter
  compiled fibonacci
  compiled for_sum
  compiled hello_world
=== fibonacci ===
Benchmark 1: r-lox
  Time (mean ± σ):      58.7 ms ±   2.8 ms    [User: 41.2 ms, System: 17.4 ms]
  Range (min … max):    55.8 ms …  66.2 ms    20 runs
 
Benchmark 2: ruby
  Time (mean ± σ):      49.2 ms ±   2.3 ms    [User: 35.4 ms, System: 13.7 ms]
  Range (min … max):    45.4 ms …  54.1 ms    20 runs
 
Benchmark 3: C
  Time (mean ± σ):     534.2 µs ±  77.4 µs    [User: 369.0 µs, System: 241.5 µs]
  Range (min … max):   343.3 µs … 691.6 µs    20 runs
 
Summary
  C ran
   92.03 ± 14.01 times faster than ruby
  109.92 ± 16.74 times faster than r-lox

=== for_sum ===
Benchmark 1: r-lox
  Time (mean ± σ):     111.5 ms ±   4.9 ms    [User: 93.2 ms, System: 18.0 ms]
  Range (min … max):   107.9 ms … 131.2 ms    20 runs
 
Benchmark 2: ruby
  Time (mean ± σ):      48.6 ms ±   1.1 ms    [User: 33.4 ms, System: 15.0 ms]
  Range (min … max):    46.2 ms …  50.9 ms    20 runs
 
Benchmark 3: C
  Time (mean ± σ):     547.7 µs ±  57.7 µs    [User: 354.1 µs, System: 240.5 µs]
  Range (min … max):   416.5 µs … 659.6 µs    20 runs
 
Summary
  C ran
   88.75 ± 9.57 times faster than ruby
  203.50 ± 23.26 times faster than r-lox

=== collatz ===
Benchmark 1: r-lox
  Time (mean ± σ):      55.8 ms ±   1.1 ms    [User: 39.2 ms, System: 16.4 ms]
  Range (min … max):    54.0 ms …  57.3 ms    20 runs
 
Benchmark 2: ruby
  Time (mean ± σ):      48.1 ms ±   1.1 ms    [User: 33.4 ms, System: 14.6 ms]
  Range (min … max):    46.4 ms …  49.9 ms    20 runs
 
Benchmark 3: C
  Time (mean ± σ):     544.4 µs ±  81.9 µs    [User: 341.5 µs, System: 249.4 µs]
  Range (min … max):   380.6 µs … 709.4 µs    20 runs
 
Summary
  C ran
   88.40 ± 13.46 times faster than ruby
  102.42 ± 15.54 times faster than r-lox

=== collatz_sequence ===
Benchmark 1: r-lox
  Time (mean ± σ):      53.9 ms ±   1.2 ms    [User: 37.6 ms, System: 16.1 ms]
  Range (min … max):    52.2 ms …  56.3 ms    20 runs
 
Benchmark 2: ruby
  Time (mean ± σ):      48.3 ms ±   1.6 ms    [User: 33.2 ms, System: 14.9 ms]
  Range (min … max):    45.9 ms …  52.1 ms    20 runs
 
Benchmark 3: C
  Time (mean ± σ):     547.2 µs ±  53.7 µs    [User: 291.9 µs, System: 273.5 µs]
  Range (min … max):   429.5 µs … 625.2 µs    20 runs
 
Summary
  C ran
   88.27 ± 9.11 times faster than ruby
   98.52 ± 9.91 times faster than r-lox

=== counter ===
Benchmark 1: r-lox
  Time (mean ± σ):      53.7 ms ±   1.4 ms    [User: 37.1 ms, System: 16.4 ms]
  Range (min … max):    51.5 ms …  56.2 ms    20 runs
 
Benchmark 2: ruby
  Time (mean ± σ):      48.2 ms ±   1.5 ms    [User: 32.5 ms, System: 15.6 ms]
  Range (min … max):    45.6 ms …  50.8 ms    20 runs
 
Benchmark 3: C
  Time (mean ± σ):     534.2 µs ±  81.0 µs    [User: 250.5 µs, System: 298.2 µs]
  Range (min … max):   398.9 µs … 705.6 µs    20 runs
 
Summary
  C ran
   90.25 ± 13.98 times faster than ruby
  100.53 ± 15.47 times faster than r-lox

=== hello_world ===
Benchmark 1: r-lox
  Time (mean ± σ):      54.0 ms ±   1.1 ms    [User: 38.0 ms, System: 15.8 ms]
  Range (min … max):    51.5 ms …  55.8 ms    20 runs
 
Benchmark 2: ruby
  Time (mean ± σ):      48.4 ms ±   1.4 ms    [User: 34.0 ms, System: 14.3 ms]
  Range (min … max):    46.1 ms …  50.9 ms    20 runs
 
Benchmark 3: C
  Time (mean ± σ):     570.6 µs ±  66.0 µs    [User: 350.2 µs, System: 278.6 µs]
  Range (min … max):   442.8 µs … 697.2 µs    20 runs
 
Summary
  C ran
   84.81 ± 10.09 times faster than ruby
   94.71 ± 11.12 times faster than r-lox

Results saved to /home/nachotower/repositories/compiladores/r-lox/benchmarks/results/
