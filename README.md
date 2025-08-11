# MetalLB

- [home](https://metallb.universe.tf/)
- [operator](https://operatorhub.io/operator/metallb-operator)

## Install

Enable `strictARP`

```bash
kubectl edit configmap -n kube-system kube-proxy
```

```yaml
apiVersion: kubeproxy.config.k8s.io/v1alpha1
kind: KubeProxyConfiguration
mode: "ipvs"
ipvs:
  strictARP: true
```

or

```bash
# see what changes would be made, returns nonzero returncode if different
kubectl get configmap kube-proxy -n kube-system -o yaml | \
sed -e "s/strictARP: false/strictARP: true/" | \
kubectl -n kube-system diff -f -

# actually apply the changes, returns nonzero returncode on errors only
kubectl get configmap kube-proxy -n kube-system -o yaml | \
sed -e "s/strictARP: false/strictARP: true/" | \
kubectl -n kube-system apply -f -
```

Deploy

```bash
# with manifest
kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.14.8/config/manifests/metallb-native.yaml

# with helm
helm repo add metallb https://metallb.github.io/metallb
helm install metallb metallb/metallb -n metallb -f helm-values.yml

# with kustomize
kubectl kustomize metallb/kustomization
kubectl apply -k metallb/kustomization
```

## Create L2 dhcp range

[doc](https://metallb.universe.tf/configuration/#layer-2-configuration)

```bash
kubectl apply -f metallb/config/l2-ipaddress.yml
```

## Requesting Specific IPs or Pools

[doc](https://metallb.universe.tf/usage/#requesting-specific-ips)

Create multiple pool with [manifest](./config/l2-ipaddress.yml)

### request specific ip

The annotation also supports a comma separated list of IPs to be used in case of Dual Stack services.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx
  annotations:
    metallb.universe.tf/loadBalancerIPs: 192.168.1.100
spec:
  ports:
  - port: 80
    targetPort: 80
  selector:
    app: nginx
  type: LoadBalancer
```

### request specific pool

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx
  annotations:
    metallb.universe.tf/address-pool: node-range
spec:
  ports:
  - port: 80
    targetPort: 80
  selector:
    app: nginx
  type: LoadBalancer
```
