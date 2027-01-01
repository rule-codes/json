#if IETF_RFC_4648
    import Coder
    public import IETF_RFC_4648
    public import JSON

    extension IETF.RFC.`4648`.Base64.URL.Unpadded: JSON.Coded {}
#endif
