#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# STAGED / UNVERIFIED.
# Neoteric's tree got these from TARGET_COMMON_QTI_COMPONENTS (audio bt usb perf
# telephony gnss ...). That variable does nothing in LineageOS 23.2, so the packages
# below are copied from device/motorola/sm8250-common (lineage-23.2), limited to
# generic CAF/Lineage modules, and excluding groups device.mk already covers
# (display, health, thermal, lights, fingerprint).
# A module that does not exist fails the build loudly: delete or replace it.
# Not ported (needs burton-specific work): power HAL. sm8250-common uses
# android.hardware.power-service.lineage-libperfmgr with a Moto ext lib + powerhint
# configs that are NOT in this tree. Use vendor/qcom/opensource/power or add your own.

# Audio
# (sound_trigger.primary.kona removed: not defined in the 23.2 tree and not in burton's stock blob list)
# audio.primary.kona is a soong_config template (audio.primary.%s) so it only exists once TARGET_BOARD_PLATFORM=kona.
PRODUCT_PACKAGES += \
    audio.primary.kona \
    audio.r_submix.default \
    audio.usb.default \
    android.hardware.soundtrigger@2.3-impl \
    libaudio-resampler \
    libqcomvoiceprocessing \
    libsndmonitor

# Bluetooth
PRODUCT_PACKAGES += \
    android.hardware.bluetooth.audio-impl \
    vendor.qti.hardware.bluetooth_audio@2.1.vendor \
    vendor.qti.hardware.btconfigstore@1.0.vendor \
    vendor.qti.hardware.btconfigstore@2.0.vendor

# USB
PRODUCT_PACKAGES += \
    android.hardware.usb-service.qti \
    init.qcom.usb.rc \
    init.qcom.usb.sh

# Telephony / IMS
PRODUCT_PACKAGES += \
    ims-ext-common \
    qti-telephony-hidl-wrapper \
    qti-telephony-utils \
    telephony-ext \
    libqti_vndfwk_detect \
    vndservicemanager

# GNSS
PRODUCT_PACKAGES += \
    android.hardware.gnss@2.1-impl-qti \
    android.hardware.gnss@2.1-service-qti \
    libbatching \
    libgeofencing \
    libgnss \
    libloc_socket

# Perf client library used by CAF blobs
PRODUCT_PACKAGES += \
    libqti-perfd-client

PRODUCT_SOONG_NAMESPACES += \
    hardware/qcom-caf/common/libqti-perfd-client \
    vendor/qcom/opensource/usb/etc \
    hardware/qcom-caf/sm8250 \
    hardware/qcom-caf/wlan \
    vendor/qcom/opensource/commonsys/display \
    vendor/qcom/opensource/commonsys-intf/display \
    vendor/qcom/opensource/dataservices \
    vendor/qcom/opensource/display

# Power HAL (bring-up stub). Replace with a real libperfmgr/QTI power HAL later.
# Without any AIDL IPower service, HintManagerService NPEs on SupportInfo.headroom
# and system_server crash-loops.
PRODUCT_PACKAGES += \
    android.hardware.power-service.example

# USB Gadget HAL (vendor/qcom/opensource/usb/vendor_product.mk enables this for kona).
# Without it usbd logs "Usb HAL not found", sys.usb.config stays "none", and adbd waits
# forever for FUNCTIONFS_BIND.
PRODUCT_PACKAGES += \
    android.hardware.usb.gadget-service.qti \
    usb_compositions.conf

PRODUCT_VENDOR_PROPERTIES += vendor.usb.use_gadget_hal=1

# USB gadget HAL maps "mtp" to ffs.mtp (UsbGadget.cpp:225), but init.qcom.usb.rc only
# creates ffs.mtp/ffs.ptp + their FunctionFS mounts when use_ffs_mtp=1. Without it the
# HAL's MTP setup fails and adbd never gets FUNCTIONFS_BIND.
PRODUCT_VENDOR_PROPERTIES += vendor.usb.use_ffs_mtp=1

# Same as vendor_product.mk for non-bengal targets. Avoids "UDC name not defined" when
# the HAL starts before init.target.rc's action sets the property.
PRODUCT_VENDOR_PROPERTIES += vendor.usb.controller=a600000.dwc3

# Fingerprint: libgf_hal.so (blob) links com.motorola.hardware.biometric.fingerprint@1.0.so, which
# hardware/motorola builds from source. Nothing depends on it from vendor, so install the vendor variant.
# Without it fingerprint.goodix.so fails dlopen, the HAL runs with a null device and crash-loops (SIGSEGV).
PRODUCT_PACKAGES += com.motorola.hardware.biometric.fingerprint@1.0.vendor
