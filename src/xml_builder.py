import xml.etree.ElementTree as ET


def build_configuration(product_id, architecture, channel, excluded_apps, languages, log_dir=None):
    if not languages:
        raise ValueError("Pilih minimal satu bahasa.")
    if not (product_id and architecture and channel):
        raise ValueError("Versi, arsitektur, dan channel harus dipilih.")

    config = ET.Element("Configuration")
    add = ET.SubElement(
        config, "Add", OfficeClientEdition=str(architecture), Channel=channel
    )
    product = ET.SubElement(add, "Product", ID=product_id)
    for lang in languages:
        ET.SubElement(product, "Language", ID=lang)
    for app in excluded_apps:
        ET.SubElement(product, "ExcludeApp", ID=app)

    ET.SubElement(config, "Display", Level="Full", AcceptEULA="FALSE")
    if log_dir:
        ET.SubElement(config, "Logging", Level="Standard", Path=str(log_dir))

    ET.indent(config, space="  ")
    return ET.tostring(config, encoding="unicode") + "\n"