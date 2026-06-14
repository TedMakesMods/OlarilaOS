#!/bin/bash
# Generate Enhanced OlarilaOS Boot Chime
# Creates a pleasant, modern startup sound

set -e

# Configuration
OUTPUT_DIR="/usr/share/olarila"
OUTPUT_FILE="$OUTPUT_DIR/boot-chime.wav"

# Check if required tools are installed
check_dependencies() {
    if ! command -v sox &> /dev/null; then
        echo "SoX (Sound eXchange) is required to generate the boot chime."
        echo "Installing..."
        apt-get install -y sox libsox-fmt-all
    fi
}

# Create output directory
create_output_dir() {
    mkdir -p "$OUTPUT_DIR"
}

# Generate boot chime
generate_chime() {
    echo "Generating OlarilaOS enhanced boot chime..."
    
    # Create a pleasant, modern boot sound
    # This creates a warm, welcoming tone similar to macOS/Windows startup sounds
    
    # Generate individual tones with harmonics
    # C5 note (523.23 Hz) - warm and inviting
    sox -n -r 44100 -c 2 /tmp/tone1.wav synth 0.3 sine 523.23 vol 0.3
    
    # E5 note (659.25 Hz) - bright and positive
    sox -n -r 44100 -c 2 /tmp/tone2.wav synth 0.3 sine 659.25 vol 0.3
    
    # G5 note (783.99 Hz) - triumphant
    sox -n -r 44100 -c 2 /tmp/tone3.wav synth 0.3 sine 783.99 vol 0.3
    
    # C6 note (1046.50 Hz) - final bright note
    sox -n -r 44100 -c 2 /tmp/tone4.wav synth 0.4 sine 1046.50 vol 0.3
    
    # Add fade in/out to each tone
    for i in 1 2 3 4; do
        sox /tmp/tone$i.wav /tmp/tone${i}_faded.wav fade t 0.05 0.3 0.1
    done
    
    # Combine tones with slight delays
    sox /tmp/tone1_faded.wav /tmp/tone2_faded.wav /tmp/tone3_faded.wav /tmp/tone4_faded.wav "$OUTPUT_FILE"
    
    # Apply final mastering
    sox "$OUTPUT_FILE" /tmp/boot_chime_mastered.wav \
        reverb 20 \
        equalizer 1000 1q 3 \
        compand 0.1 0.3 -90/-60/-60/-40/-40/-20/-20/0/-20/0 6
    
    # Convert to final format
    sox /tmp/boot_chime_mastered.wav -r 44100 -c 2 -b 16 "$OUTPUT_FILE"
    
    # Clean up temporary files
    rm -f /tmp/tone*.wav /tmp/boot_chime_mastered.wav
    
    echo "Boot chime generated: $OUTPUT_FILE"
    echo "You can test it with: aplay $OUTPUT_FILE"
}

# Main function
main() {
    echo "OlarilaOS Boot Chime Generator"
    echo "=============================="
    echo ""
    
    check_dependencies
    create_output_dir
    generate_chime
    
    echo ""
    echo "Boot chime generation completed!"
    echo "The boot chime will play on next system startup."
}

# Run main function
main
