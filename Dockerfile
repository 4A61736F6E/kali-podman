FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive

# Update and upgrade the base system
RUN apt-get update && apt-get -y upgrade

# Install necessary packages
RUN apt-get install -y sudo zsh curl wget git vim net-tools iputils-ping nmap \
    python3 python3-pip build-essential libssl-dev zlib1g-dev libbz2-dev \
    libreadline-dev libsqlite3-dev dnsutils file

# Create and configure user
RUN useradd -m -s /bin/bash kali && \
    echo 'kali ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers && \
    mkdir -p /home/kali/shared && \
    chown -R kali:kali /home/kali/shared

# Install pyenv as user 'kali' (this needs to run as the 'kali' user)
USER kali
WORKDIR /home/kali

RUN curl https://pyenv.run | bash
# Append pyenv init commands to .bashrc (ensure proper line continuation and no syntax errors)
RUN echo 'export PATH="$HOME/.pyenv/bin:$PATH"' >> ~/.bashrc && \
    echo 'eval "$(pyenv init --path)"' >> ~/.bashrc && \
    echo 'eval "$(pyenv init -)"' >> ~/.bashrc && \
    echo 'eval "$(pyenv virtualenv-init -)"' >> ~/.bashrc

# Install Poetry (still as kali user, after Python is installed)
RUN curl -sSL https://install.python-poetry.org | python3 - && \
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && \
    echo 'export POETRY_HOME="$HOME/.local"' >> ~/.bashrc && \
    echo 'export POETRY_VIRTUALENVS_IN_PROJECT=true' >> ~/.bashrc && \
    echo 'export POETRY_CACHE_DIR="$HOME/.cache/poetry"' >> ~/.bashrc && \
    echo 'export POETRY_NO_INTERACTION=1' >> ~/.bashrc && \
    echo 'export POETRY_VIRTUALENVS_CREATE=false' >> ~/.bashrc

# Customize shell
RUN sed -i 's/PROMPT_ALTERNATIVE=twoline/PROMPT_ALTERNATIVE=oneline/' /home/kali/.bashrc
RUN sed -i 's/NEWLINE_BEFORE_PROMPT=yes/NEWLINE_BEFORE_PROMPT=no/' /home/kali/.bashrc


# Back to root if needed, or keep as kali
WORKDIR /home/kali/
CMD [ "bash" ]
