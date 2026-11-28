interfaces {
    dummy dum0 {
        address "10.255.255.1/32"
        description "Loopback"
    }
    ethernet eth0 {
        description "Management Interface"
    }
    ethernet eth1 {
        address "10.0.12.1/30"
        description "para r2"
        mtu "9500"
    }
    ethernet eth2 {
        address "10.0.13.1/30"
        description "para r3"
        mtu "9500"
    }
    loopback lo {
    }
}
protocols {
    ospf {
        area 0 {
            network "10.255.255.1/32"
            network "10.0.12.0/30"
            network "10.0.13.0/30"
        }
        interface eth1 {
            network "point-to-point"
        }
        interface eth2 {
            network "point-to-point"
        }
        parameters {
            router-id "10.255.255.1"
        }
    }
}
system {
    host-name "r1"
    login {
        user admin {
            authentication {
                plaintext-password "admin"
            }
        }
    }
}
