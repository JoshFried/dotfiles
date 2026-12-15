#!/bin/bash
# Handle front_app_switched. INFO supplies the application name used for the label
# and the icon lookup.


if [ "$SENDER" = "front_app_switched" ]; then
    sketchybar --set "$NAME" \
        label="$INFO" \
        icon="$("$CONFIG_DIR/plugins/icon_map_fn.sh" "$INFO")"
fi
