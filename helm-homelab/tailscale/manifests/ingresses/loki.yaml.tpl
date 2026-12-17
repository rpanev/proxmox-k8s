apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: loki-tailscale
  namespace: ${LOKI_NAMESPACE}
  labels:
    app.kubernetes.io/managed-by: homelab
    homelab.panev.cloud/access: tailscale
spec:
  ingressClassName: tailscale
  defaultBackend:
    service:
      name: ${LOKI_RELEASE}-gateway
      port:
        number: 80
  tls:
    - hosts:
        - ${LOKI_HOSTNAME}
