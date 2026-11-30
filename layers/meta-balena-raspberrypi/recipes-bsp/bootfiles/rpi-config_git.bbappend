do_deploy:append() {
    # Disable firmware splash by default
    echo "disable_splash=1" >>${DEPLOYDIR}/bootfiles/config.txt

    # Enable audio (loads snd_bcm2835)
    echo "dtparam=audio=on" >> ${DEPLOYDIR}/bootfiles/config.txt

	echo "dtoverlay=dwc2,dr_mode=host" >> ${DEPLOYDIR}/bootfiles/config.txt

    # Disable firmware warnings showing in non-debug images
    if ! ${@bb.utils.contains('DISTRO_FEATURES','osdev-image','true','false',d)}; then
        echo "avoid_warnings=1" >>${DEPLOYDIR}/bootfiles/config.txt
    fi

    # Board lines (the Seeed overlay and the buses/parameters the board
    # needs) come from meta-seeed-cm4's SEEED_BOARD_CONFIG, the same list
    # the standalone meta-seeed-cm4 images write, so a board fix made
    # there reaches balenaOS too. Only balenaOS choices are added below.
    for line in ${SEEED_BOARD_CONFIG}; do
        echo "$line" >> ${DEPLOYDIR}/bootfiles/config.txt
    done

    # disable-bt gives the PL011 to GPIO14/15, the Type-C debug UART of
    # these boards (CH343 on R100x/R110x), so serial0 and the console are
    # ttyAMA0. Bluetooth on CM4 modules with wireless is lost; Raspberry
    # Pi OS instead keeps Bluetooth on the PL011 and puts the console on
    # the mini-UART.
    if [ "${MACHINE}" = "seeed-recomputer-r100x" ] \
        || [ "${MACHINE}" = "seeed-recomputer-r110x" ] \
        || [ "${MACHINE}" = "seeed-reterminal" ]; then
        echo "dtoverlay=disable-bt" >> ${DEPLOYDIR}/bootfiles/config.txt
    fi

    # KMS for the DSI panels of reTerminal and reTerminal DM. The boxes
    # (R100x/R110x/reRouter) go without: vc4-kms-v3d,cma-320 died at kernel
    # entry on 1GiB CM4 modules, the CMA reservation leaving the kernel
    # without usable memory.
    if [ "${MACHINE}" = "seeed-reterminal" ] \
        || [ "${MACHINE}" = "seeed-reterminal-DM" ]; then
        echo "dtoverlay=vc4-kms-v3d-pi4" >> ${DEPLOYDIR}/bootfiles/config.txt
    fi
}

do_deploy:append:fincm3() {
	# Use the Balena Fin device tree overlay
	echo "dtoverlay=balena-fin" >> ${DEPLOYDIR}/bootfiles/config.txt
}

do_deploy:append:npe-x500-m3() {
  # Use the NPE X500 M3 device tree overlay
  echo "dtoverlay=npe-x500-m3" >> ${DEPLOYDIR}/bootfiles/config.txt
}

do_deploy:append:revpi-connect() {
	# Use the RevPi Connect device tree overlay
	echo "dtoverlay=revpi-connect" >> ${DEPLOYDIR}/bootfiles/config.txt
}

do_deploy:append:revpi-connect-s() {
	# Use the RevPi Connect device tree overlay
	echo "dtoverlay=revpi-connect" >> ${DEPLOYDIR}/bootfiles/config.txt
        echo "dtoverlay=dwc2" >> ${DEPLOYDIR}/bootfiles/config.txt
        echo "dr_mode=host" >> ${DEPLOYDIR}/bootfiles/config.txt
}

# the RevPi Connect 4 features a HAT EEPROM and the overlay name to be used is available the EEPROM so no need for a dtoverlay statement for that
do_deploy:append:revpi-connect-4() {
	echo "dtoverlay=dwc2,dr_mode=host" >> ${DEPLOYDIR}/bootfiles/config.txt
	# RevPi Connect 4 can have issues connecting to wifi AP's when using the default PCB antenna - configure to use external - even if no external
	# antenna is connected, the pigtail still provides improvement
	echo "dtparam=ant2" >> ${DEPLOYDIR}/bootfiles/config.txt
}

do_deploy:append:raspberrypi3-unipi-neuron() {
	# Use the dt overlays required by the UniPi Neuron family of boards
	echo "dtoverlay=neuronee" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=i2c-rtc,mcp7941x" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=neuron-spi-new" >> ${DEPLOYDIR}/bootfiles/config.txt
}

do_deploy:append:raspberrypi4-superhub() {
	# Disable spi0
	sed -i '/dtparam=spi=on/ c\dtparam=spi=off' ${DEPLOYDIR}/bootfiles/config.txt

	# Use the dt overlays required by the raspberrypi4 superhub boards
	echo "dtparam=ant2" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=dwc2,dr_mode=host" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=i2c-rtc,pcf8563" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=pca953x,pca9555" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=pca953x,pca9555,addr=0x21" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=pca953x,pca9555,addr=0x22" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=uart3" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=uart5" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=ed-gpio-wdt" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=ed-spi1-1cs" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=ed-infineon-tpm" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=ed-sdhost" >> ${DEPLOYDIR}/bootfiles/config.txt
}

do_deploy:append:raspberrypi4-unipi-neuron() {
	# Use the dt overlays required by the UniPi Neuron family of boards
	echo "dtoverlay=neuronee" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=i2c-rtc,mcp7941x" >> ${DEPLOYDIR}/bootfiles/config.txt
	echo "dtoverlay=neuron-spi-new" >> ${DEPLOYDIR}/bootfiles/config.txt
}

# On Raspberry Pi 3 and Raspberry Pi Zero WiFi, serial ttyS0 console is only
# usable if ENABLE_UART = 1. On OS development images, we want serial console
# available, production devices can enable it with a configuration variable.
ENABLE_UART ?= "${@bb.utils.contains('DISTRO_FEATURES','osdev-image','1','0',d)}"

do_deploy:append:raspberrypi4() {
	# Enable otg_mode on CM4 as per https://www.raspberrypi.com/documentation/computers/config_txt.html#otg_mode-raspberry-pi-4-only
	cat >> ${DEPLOYDIR}/bootfiles/config.txt << EOF

[cm4]
otg_mode=1
EOF
}
