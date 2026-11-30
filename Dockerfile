# syntax=docker/dockerfile:1.6

ARG ROS_DISTRO=jazzy

FROM ros:${ROS_DISTRO}-perception
ARG ROS_DISTRO
ARG ROS_USER=ros
ARG USER_ID=1001
ARG GROUP_ID=${USER_ID}
ARG DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=${ROS_DISTRO} \
    ROS_USER=${ROS_USER} \
    USER_ID=${USER_ID} \
    GROUP_ID=${GROUP_ID} \
    WS_DIR=/home/${ROS_USER}/ros2_ws \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8
SHELL ["/bin/bash", "-c"]

############################
# Base tools and locale
############################
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        nano \
        vim \
        less \
        locales \
        tzdata \
        curl \
        wget \
        gnupg \
        lsb-release \
        ca-certificates \
        git \
    && rm -rf /var/lib/apt/lists/* \
    && sed -i 's/^# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen \
    && update-locale LANG=en_US.UTF-8

############################
# ROS user (no sudo: the container never runs as root)
############################
RUN if ! getent group "${ROS_USER}" >/dev/null 2>&1; then \
      groupadd --gid "${GROUP_ID}" "${ROS_USER}"; \
    fi \
    && if ! id -u "${ROS_USER}" >/dev/null 2>&1; then \
      useradd --uid "${USER_ID}" --gid "${GROUP_ID}" --create-home --shell /bin/bash "${ROS_USER}"; \
    fi \
    && install -d -o "${ROS_USER}" -g "${ROS_USER}" /home/"${ROS_USER}"/.config

############################
# RealSense
############################
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ros-${ROS_DISTRO}-librealsense2* \
        ros-${ROS_DISTRO}-realsense2-* \
        ros-${ROS_DISTRO}-rviz2 \
        ros-${ROS_DISTRO}-rmw-cyclonedds-cpp \
    && rm -rf /var/lib/apt/lists/*

############################
# Shell config and entrypoint
############################
COPY --chown=${ROS_USER}:${ROS_USER} --chmod=644 <<'EOF' /home/${ROS_USER}/.bashrc
# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

source /opt/ros/$ROS_DISTRO/setup.bash
EOF

RUN install -d -o "${ROS_USER}" -g "${ROS_USER}" "${WS_DIR}" "${WS_DIR}/src"

############################
# Usable by any UID
############################
# The container never runs as root: compose sets `user: UID:GID` at runtime.
# Make the ros home writable for whatever UID that is, and point HOME/ROS_HOME
# there explicitly (a UID without a passwd entry would otherwise get HOME=/).
RUN chmod -R a+rwX /home/${ROS_USER}
ENV HOME=/home/${ROS_USER} \
    ROS_HOME=/home/${ROS_USER}/.ros

USER ${ROS_USER}
WORKDIR ${WS_DIR}/src
# Entrypoint inherited from the ros base image (/ros_entrypoint.sh): sources ROS, then exec "$@".
CMD ["bash"]
