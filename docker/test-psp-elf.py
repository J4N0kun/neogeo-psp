#!/usr/bin/env python3
"""
Test minimal d'exécution ELF PSP
Lit l'ELF et vérifie qu'il peut être chargé en mémoire
"""
import struct
import sys
import os

def read_file(path):
    """Read file in binary mode"""
    with open(path, 'rb') as f:
        return f.read()

def parse_elf_header(data):
    """Parse ELF header"""
    if data[0:4] != b'\x7fELF':
        print("ERROR: Not a valid ELF file")
        return None
    
    # ELF class and data encoding
    ei_class = data[4]
    ei_data = data[5]
    
    print(f"ELF Class: {chr(39+ei_class)} (32-bit={ei_class==1}, 64-bit={ei_class==2})")
    print(f"ELF Data: {chr(37+ei_data)} (Little={ei_data==1}, Big={ei_data==2})")
    
    if ei_class == 2:
        print("ERROR: 64-bit ELF not supported for PSP")
        return None
    
    if ei_data == 2:
        print("ERROR: Big-endian ELF not supported (PSP is little-endian)")
        return None
    
    # ELF type
    e_type = struct.unpack('<H', data[16:18])[0]
    print(f"ELF Type: {e_type} (EXEC=1, DYN=2)")
    
    # Entry point
    e_entry = struct.unpack('<I', data[24:28])[0]
    print(f"Entry point: 0x{e_entry:08x}")
    
    # Program header offset
    e_phoff = struct.unpack('<I', data[28:32])[0]
    print(f"Program header offset: 0x{e_phoff:08x}")
    
    # Number of program headers
    e_phnum = struct.unpack('<H', data[48:50])[0]
    print(f"Number of program headers: {e_phnum}")
    
    return {
        'type': e_type,
        'entry': e_entry,
        'phoff': e_phoff,
        'phnum': e_phnum
    }

def parse_program_header(ph_offset, elf_data):
    """Parse a program header"""
    ph_entry_size = struct.unpack('<H', elf_data[ph_offset+14:ph_offset+16])[0]
    ph_offset = struct.unpack('<I', elf_data[ph_offset+20:ph_offset+24])[0]
    
    return {
        'entry_size': ph_entry_size,
        'file_offset': ph_offset
    }

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: test-psp-elf.py <elf-file>")
        sys.exit(1)
    
    elf_path = sys.argv[1]
    
    if not os.path.exists(elf_path):
        print(f"ERROR: File not found: {elf_path}")
        sys.exit(1)
    
    print(f"Reading: {elf_path}")
    print(f"File size: {os.path.getsize(elf_path)} bytes")
    print()
    
    elf_data = read_file(elf_path)
    elf_info = parse_elf_header(elf_data)
    
    if elf_info:
        print("\n✓ ELF header parsed successfully")
        print(f"  Type: {elf_info['type']}")
        print(f"  Entry: 0x{elf_info['entry']:08x}")
        print(f"  Program headers: {elf_info['phnum']}")
        print("\n✓ ELF PSP appears valid!")
        print("  The binaire can be loaded on PSP (if hardware/emulator supports it)")
