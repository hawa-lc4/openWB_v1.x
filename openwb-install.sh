#!/bin/bash
# this is a simplified installation script to install openWB 1.9 an my Raspberry Pi 4B with OS Debian 12 (Bookworm).
# Python 3.11.2, as included in Debian 12 OS, is installed in a virtual environment together with the Python packages
# needed by openWB 1.9. The depending packages are listed in newly created file 'python-requirements.txt'.

# uncomment next to print every command in shell script and wait for confirmation before executing it:
# trap 'read -p "run: $BASH_COMMAND"' DEBUG

apt_install() {
    # Avoid marking installed packages as manual by only installing missing ones
    local pkg=
    local pkgs=()
    local ok
    for pkg in "$@"; do
        ok=$(dpkg-query --list "$pkg" 2>/dev/null|tail -1|grep ^ii || true)
        if [[ -z "$ok" ]]; then pkgs+=( "$pkg" ); fi
    done
    if (("${#pkgs[@]}")); then
				echo "installing now: ${pkgs[@]}"
				sleep 5
        sudo apt install -qy "${pkgs[@]}"
    fi
}

echo "install required packages..."
sudo apt update
apt_install vim bc apache2 php php-gd php-curl php-xml php-json libapache2-mod-php jq raspberrypi-kernel-headers i2c-tools git mosquitto mosquitto-clients socat sshpass python3-lxml
if [ ! -f /home/pi/ssl_patched ]; then
	# sudo apt-get -qq install -y openssl libcurl3 curl libgcrypt20 libgnutls30 libssl1.1 libcurl3-gnutls libssl1.0.2 php7.0-cli php7.0-gd php7.0-opcache php7.0 php7.0-common php7.0-json php7.0-readline php7.0-xml php7.0-curl libapache2-mod-php7.0
	apt_install openssl curl libgcrypt20 libgnutls30 libssl1.1 libcurl3-gnutls
	touch /home/pi/ssl_patched
fi
echo "...done"

echo "check for timezone"
if  grep -Fxq "Europe/Berlin" /etc/timezone
then
	echo "...ok"
else
	sudo /bin/su -c "echo 'Europe/Berlin' > /etc/timezone"
	sudo dpkg-reconfigure -f noninteractive tzdata
	sudo cp /usr/share/zoneinfo/Europe/Berlin /etc/localtime
	echo "...changed"
fi

echo "check for i2c bus"
# if grep -Fxq "i2c-bcm2835" /etc/modules
# then
# 	echo "...ok"
# else
# 	# echo "i2c-dev" >> /etc/modules
# 	echo "i2c-bcm2708" >> /etc/modules
# 	echo "i2c-bcm2835" >> /etc/modules
# 	echo "dtparam=i2c1=on" >> /etc/modules
# 	echo "dtparam=i2c_arm=on" >> /etc/modules
# fi
echo "enabling and configuration of i2c bus components is done by raspi-config and stored in /boot/firmware/config.txt!"

echo "check for initial git clone"
if [ ! -d /var/www/html/openWB/web ]; then
	cd /var/www/html/
	sudo git clone https://github.com/hawa-lc4/openWB_v1.x.git --branch adapt_RPI-4B openWB
	if [ $? != 0 ]; then
		echo "Error cloning repository; pls. fix folder /var/www/html/openWB"
		exit 1
	fi
	sudo chown -R pi:pi openWB 
	echo "... git cloned"
else
	echo "...ok"
fi

if ! grep -Fq "bootmodus=" /var/www/html/openWB/openwb.conf
then
	echo "bootmodus=3" >> /var/www/html/openWB/openwb.conf
fi

echo "check for ramdisk" 
if ! grep -Fxq "tmpfs /var/www/html/openWB/ramdisk tmpfs nodev,nosuid,size=32M 0 0" /etc/fstab 
then
	sudo /bin/su -c "echo 'tmpfs /var/www/html/openWB/ramdisk tmpfs nodev,nosuid,size=32M 0 0' >> /etc/fstab"
fi
if ! [ -d /var/www/html/openWB/ramdisk ]
then
	sudo mkdir -p /var/www/html/openWB/ramdisk
fi
sudo systemctl daemon-reload
sudo mount -a
echo "0" > /var/www/html/openWB/ramdisk/ladestatus
echo "0" > /var/www/html/openWB/ramdisk/llsoll
echo "0" > /var/www/html/openWB/ramdisk/soc
echo "...created"


# start mosquitto
sudo service mosquitto start

# check for mosquitto configuration
if [ ! -f /etc/mosquitto/conf.d/openwb.conf ]; then
	echo "updating mosquitto config file"
	sudo cp /var/www/html/openWB/web/files/mosquitto.conf /etc/mosquitto/conf.d/openwb.conf
	sudo service mosquitto reload
fi

echo "disable cronjob logging"
if grep -Fxq "EXTRA_OPTS=\"-L 0\"" /etc/default/cron
then
	echo "...ok"
else
	sudo /bin/su -c "echo 'EXTRA_OPTS=\"-L 0\"' >> /etc/default/cron"
fi

#prepare for Buster and newer
echo -n "fix upload limit of php components ..."
if [ -d "/etc/php/7.0/" ]; then
	echo "OS Stretch (Debian 9)"
	sudo /bin/su -c "echo 'upload_max_filesize = 300M' > /etc/php/7.0/apache2/conf.d/20-uploadlimit.ini"
	sudo /bin/su -c "echo 'post_max_size = 300M' >> /etc/php/7.0/apache2/conf.d/20-uploadlimit.ini"
elif [ -d "/etc/php/7.3/" ]; then
	echo "OS Buster (Debian 10)"
	sudo /bin/su -c "echo 'upload_max_filesize = 300M' > /etc/php/7.3/apache2/conf.d/20-uploadlimit.ini"
	sudo /bin/su -c "echo 'post_max_size = 300M' >> /etc/php/7.3/apache2/conf.d/20-uploadlimit.ini"
elif [ -d "/etc/php/7.4/" ]; then
	echo "OS Bullseye (Debian 11)"
	sudo /bin/su -c "echo 'upload_max_filesize = 300M' > /etc/php/7.4/apache2/conf.d/20-uploadlimit.ini"
	sudo /bin/su -c "echo 'post_max_size = 300M' >> /etc/php/7.4/apache2/conf.d/20-uploadlimit.ini"
elif [ -d "/etc/php/8.1/" ]; then
	echo "OS Bullseye (Debian 11)"
	sudo /bin/su -c "echo 'upload_max_filesize = 300M' > /etc/php/8.1/apache2/conf.d/20-uploadlimit.ini"
	sudo /bin/su -c "echo 'post_max_size = 300M' >> /etc/php/8.1/apache2/conf.d/20-uploadlimit.ini"
elif [ -d "/etc/php/8.2/" ]; then
	echo "OS Bookworm (Debian 12)"
	sudo /bin/su -c "echo 'upload_max_filesize = 300M' > /etc/php/8.2/apache2/conf.d/20-uploadlimit.ini"
	sudo /bin/su -c "echo 'post_max_size = 300M' >> /etc/php/8.2/apache2/conf.d/20-uploadlimit.ini"
fi
echo "...limit fixed"

echo "prevent apache2 error messages"
# "Could not reliably determine the server's fully qualified domain name " (AH00558)
if  grep -Fxq "ServerName 127.0.0.1" /etc/apache2/apache2.conf
then
	echo "...ok"
else
	sudo /bin/su -c "echo 'ServerName 127.0.0.1' > /etc/apache2/apache2.conf"
	echo "...changed"
fi

echo "installing python packages and create Python virtual environment for openWB 1.9"
if [ `whoami` != "pi" ]; then
	echo "run script as user pi only!"
	exit 2
elif [ -d /home/pi/openwb1-venv ]; then
	echo "...Python virtual environment seems already being installed"
	source /home/pi/openwb1-venv/bin/activate
	pip3 install -r /var/www/html/openWB/python-requirements.txt
	pip3 install --upgrade urllib3
else
	apt_install python3-venv
	python3 -m venv /home/pi/openwb1-venv
	source /home/pi/openwb1-venv/bin/activate
	pip3 install -r /var/www/html/openWB/python-requirements.txt
	pip3 install --upgrade urllib3
fi
echo "...done"

if ! sudo grep -Fq "www-data" /etc/sudoers.d/010_pi-nopasswd
then
	sudo chmod +w /etc/sudoers.d/010_pi-nopasswd
	myHostName=`hostname`
	sudo /bin/su -c "echo 'www-data $myHostName=(ALL) NOPASSWD: ALL' >> /etc/sudoers.d/010_pi-nopasswd"
	sudo chmod -w /etc/sudoers.d/010_pi-nopasswd
fi
# avoid flooding of journald logfile by calling regel.sh every 10 seconds (sudo, cron)
if ! sudo grep -Fq "Defaults:pi " /etc/sudoers.d/010_pi-nopasswd
then
	echo "to avoid logfiles from being flooded by activities of user pi,"
	echo "they are suppressed in file '/etc/sudoers.d/010_pi-nopasswd'. Please check!"
	sudo chmod +w /etc/sudoers.d/010_pi-nopasswd
	sudo /bin/su -c "sed -i '1s/.*$/Defaults:pi !logfile, !syslog\n&/g' /etc/sudoers.d/010_pi-nopasswd"
	sudo chmod -w /etc/sudoers.d/010_pi-nopasswd
fi
if ! grep -Fq "quiet uid = 0 ruser = pi" /etc/pam.d/common-session-noninteractive || ! grep -Fq "quiet user = pi" /etc/pam.d/common-session-noninteractive
then
	echo "further it is good advice to prevent journald log files from being flooded by activities of user pi"
	echo "to add the following lines to '/etc/pam.d/common-session-noninteractive' right above the entry:"
	echo "'session required        pam_unix.so'"
	echo "'session [success=2 default=ignore] pam_succeed_if.so service in cron:sudo quiet uid = 0 ruser = pi'"
	echo "'session [success=1 default=ignore] pam_succeed_if.so service in cron:sudo quiet user = pi'"
	echo "please make sure this change is not conflicting with other customized entries there."
fi

chmod 777 /var/www/html/openWB/openwb.conf
chmod +x /var/www/html/openWB/modules/*
chmod +x /var/www/html/openWB/runs/*
chmod +x /var/www/html/openWB/*.sh
sudo touch /var/log/openWB.log
sudo chmod 777 /var/log/openWB.log
echo -e "Software download and basic configuration is done.\nNow starting openWB the first time."
echo -e "This will take about 2 minutes, please wait ..."
sudo -u pi /var/www/html/openWB/runs/atreboot.sh &
sleep 120
