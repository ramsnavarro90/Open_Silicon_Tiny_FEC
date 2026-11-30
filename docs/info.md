<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The tiny FEC consist in a encoder and decoder with a loopback feature enabled by default.
It that automatically connects the encoder outputs to decoder inputs. Additionally it
has an error injection feature.
So user should estimulante decoder data input 

## How to test

User should stimulate decoder data input along with error injection selection.
Decoder should be able to correct error injected if any.

## External hardware

You may be able to stimulate data to the FEC using a microcontroller or an FPGA 
with the right sequence.
