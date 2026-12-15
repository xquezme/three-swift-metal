import Foundation

enum TestVectors {
    private static func data(_ base64: String) -> Data {
        Data(base64Encoded: base64, options: .ignoreUnknownCharacters)!
    }

    static let storedPayload = data(
        """
        VGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4KVGhlIHF1aWNrIGJyb3duIGZveCBq
        dW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4KVGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRv
        Zy4KVGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4KVGhlIHF1aWNrIGJyb3duIGZv
        eCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4KVGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5
        IGRvZy4KVGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4KVGhlIHF1aWNrIGJyb3du
        IGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4K
        """
    )

    static let storedRaw = data(
        """
        AWgBl/5UaGUgcXVpY2sgYnJvd24gZm94IGp1bXBzIG92ZXIgdGhlIGxhenkgZG9nLgpUaGUgcXVpY2sgYnJvd24g
        Zm94IGp1bXBzIG92ZXIgdGhlIGxhenkgZG9nLgpUaGUgcXVpY2sgYnJvd24gZm94IGp1bXBzIG92ZXIgdGhlIGxh
        enkgZG9nLgpUaGUgcXVpY2sgYnJvd24gZm94IGp1bXBzIG92ZXIgdGhlIGxhenkgZG9nLgpUaGUgcXVpY2sgYnJv
        d24gZm94IGp1bXBzIG92ZXIgdGhlIGxhenkgZG9nLgpUaGUgcXVpY2sgYnJvd24gZm94IGp1bXBzIG92ZXIgdGhl
        IGxhenkgZG9nLgpUaGUgcXVpY2sgYnJvd24gZm94IGp1bXBzIG92ZXIgdGhlIGxhenkgZG9nLgpUaGUgcXVpY2sg
        YnJvd24gZm94IGp1bXBzIG92ZXIgdGhlIGxhenkgZG9nLgo=
        """
    )

    static let fixedPayload = data(
        """
        Zml4ZWQgaHVmZm1hbiBibG9jazogdGhyZWUtc3dpZnQgcHVyZSBzd2lmdCBjb2RlYw==
        """
    )

    static let fixedRaw = data(
        """
        S8usSE1RyChNS8tNzFNIyslPzrZSKMkoSk3VLS7PTCtRKCgtSlWAMJPzU1KTAQ==
        """
    )

    static let dynamicPayload = data(
        """
        VGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJl
        bmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBh
        cnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUg
        b25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRh
        aW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwg
        YXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFu
        ZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRo
        IE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tz
        dW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lm
        dCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUs
        IGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1
        cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBp
        bmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5q
        cyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxl
        IG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMg
        dGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVj
        IG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0
        IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRo
        ZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhy
        ZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRl
        cmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNp
        bmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25s
        eSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5l
        ciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMg
        dGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBj
        b250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1l
        dGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1z
        LCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwg
        d2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNo
        ZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUg
        U3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZs
        YXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0
        byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93
        bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhy
        ZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1v
        ZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBv
        cnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBj
        b2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVT
        d2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVy
        LiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcu
        ClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSBy
        ZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBw
        YXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhl
        IG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250
        YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFs
        IGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBh
        bmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0
        aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNr
        c3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dp
        ZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRl
        LCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBw
        dXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMg
        aW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUu
        anMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVs
        ZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRz
        IHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2Rl
        YyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lm
        dCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBU
        aGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRo
        cmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5k
        ZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJz
        aW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9u
        bHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWlu
        ZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFz
        IHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQg
        Y29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBN
        ZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3Vt
        cywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQs
        IHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBj
        aGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJl
        IFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5m
        bGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVlU3dpZnQgcG9ydHMgdGhyZWUuanMg
        dG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJlci4gVGhlIGNvZGVjIG1vZHVsZSBv
        d25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5nLgpUaHJlZVN3aWZ0IHBvcnRzIHRo
        cmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkgcmVuZGVyZXIuIFRoZSBjb2RlYyBt
        b2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIgcGFyc2luZy4KVGhyZWVTd2lmdCBw
        b3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRoZSBvbmx5IHJlbmRlcmVyLiBUaGUg
        Y29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29udGFpbmVyIHBhcnNpbmcuClRocmVl
        U3dpZnQgcG9ydHMgdGhyZWUuanMgdG8gcHVyZSBTd2lmdCwgd2l0aCBNZXRhbCBhcyB0aGUgb25seSByZW5kZXJl
        ci4gVGhlIGNvZGVjIG1vZHVsZSBvd25zIGluZmxhdGUsIGNoZWNrc3VtcywgYW5kIGNvbnRhaW5lciBwYXJzaW5n
        LgpUaHJlZVN3aWZ0IHBvcnRzIHRocmVlLmpzIHRvIHB1cmUgU3dpZnQsIHdpdGggTWV0YWwgYXMgdGhlIG9ubHkg
        cmVuZGVyZXIuIFRoZSBjb2RlYyBtb2R1bGUgb3ducyBpbmZsYXRlLCBjaGVja3N1bXMsIGFuZCBjb250YWluZXIg
        cGFyc2luZy4KVGhyZWVTd2lmdCBwb3J0cyB0aHJlZS5qcyB0byBwdXJlIFN3aWZ0LCB3aXRoIE1ldGFsIGFzIHRo
        ZSBvbmx5IHJlbmRlcmVyLiBUaGUgY29kZWMgbW9kdWxlIG93bnMgaW5mbGF0ZSwgY2hlY2tzdW1zLCBhbmQgY29u
        dGFpbmVyIHBhcnNpbmcuCjAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5
        MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1
        Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAx
        MjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3
        ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTIzNDU2Nzg5MDEyMzQ1Njc4OQ==
        """
    )

    static let dynamicRaw = data(
        """
        7c7LDYMwEATQO1VsAcjK/1NETtCAZS/BiVmjtRFK9zFpIA3MbTQzh9ePytytYSg0Jy2ZylaYVw2J5kWZfmNLaygj
        PbjYSHZ7MSWJH1IWz8pqqK+VS54dTckvse6rZAoyRFu4JTeye+dlyi1Z8fUpxQZhpdlqDvI0TQ8KKKCAAgoooIAC
        CiiggAIKKKCAAgoooIACiml2+8PxdL5cb3ekf+kL
        """
    )

    static let zlibPayload = data(
        """
        emxpYiB3cmFwcGVyIHBheWxvYWQgd2l0aCBhZGxlci0zMiBjaGVja3N1bSB6bGliIHdyYXBwZXIgcGF5bG9hZCB3
        aXRoIGFkbGVyLTMyIGNoZWNrc3VtIHpsaWIgd3JhcHBlciBwYXlsb2FkIHdpdGggYWRsZXItMzIgY2hlY2tzdW0g
        emxpYiB3cmFwcGVyIHBheWxvYWQgd2l0aCBhZGxlci0zMiBjaGVja3N1bSA=
        """
    )

    static let zlibData = data(
        """
        eNqryslMUigvSiwoSC1SKEiszMlPTFEozyzJUEhMyUkt0jU2UkjOSE3OLi7NVagaBGoBWC5AFQ==
        """
    )

    static let gzipPayload = data(
        """
        Z3ppcCB3cmFwcGVyIHBheWxvYWQgd2l0aCBjcmMzMiBhbmQgaXNpemUgZ3ppcCB3cmFwcGVyIHBheWxvYWQgd2l0
        aCBjcmMzMiBhbmQgaXNpemUgZ3ppcCB3cmFwcGVyIHBheWxvYWQgd2l0aCBjcmMzMiBhbmQgaXNpemUgZ3ppcCB3
        cmFwcGVyIHBheWxvYWQgd2l0aCBjcmMzMiBhbmQgaXNpemUg
        """
    )

    static let gzipData = data(
        """
        H4sIAAAAAAAC/0uvyixQKC9KLChILVIoSKzMyU9MUSjPLMlQSC5KNjZSSMxLUcgszqxKVUgfUJUAOsSY+KgAAAA=
        """
    )

    static let gzipFlagsPayload = data(
        """
        Z3ppcCBoZWFkZXIgZmxhZ3MgRkVYVFJBIEZOQU1FIEZDT01NRU5UIEZIQ1JDIHBheWxvYWQgZ3ppcCBoZWFkZXIg
        ZmxhZ3MgRkVYVFJBIEZOQU1FIEZDT01NRU5UIEZIQ1JDIHBheWxvYWQgZ3ppcCBoZWFkZXIgZmxhZ3MgRkVYVFJB
        IEZOQU1FIEZDT01NRU5UIEZIQ1JDIHBheWxvYWQg
        """
    )

    static let gzipFlagsData = data(
        """
        H4sIHgAAAAAA/wQAQUIA/3QudHh0AGNvZGVjAGDzS6/KLFDISE1MSS1SSMtJTC9WcHONCAlyVHDzc/R1VXBz9vf1
        dfULUXDzcA5yVihIrMzJT0xRSKejLgCsZzppogAAAA==
        """
    )

    static let emptyRaw = data(
        """
        AwA=
        """
    )

    static let emptyZlib = data(
        """
        eNoDAAAAAAE=
        """
    )

    static let emptyGzip = data(
        """
        H4sIAAAAAAAC/wMAAAAAAAAAAAA=
        """
    )

    static let invalidBlockType = data(
        """
        Bw==
        """
    )

    static let invalidStoredLength = data(
        """
        AQUAAAA=
        """
    )

    static let invalidDistance = data(
        """
        AwI=
        """
    )

    static let invalidDistanceAfterLiteral = data(
        """
        cwRC
        """
    )

    static let invalidSymbol286 = data(
        """
        GwM=
        """
    )

    static let invalidHuffmanTree = data(
        """
        BQCSAA==
        """
    )

    static let gzipFlagsHeaderCRCOffset = 28
    static let gzipFlagsHeaderLength = 30

    struct RoundTrip {
        let payload: Data
        let raw: Data
        let zlib: Data
        let gzip: Data
    }

    static let roundTrips: [RoundTrip] = [
        RoundTrip(
            payload: data(
                """
                YQ==
                """
            ),
            raw: data(
                """
                SwQA
                """
            ),
            zlib: data(
                """
                eNpLBAAAYgBi
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/0sEAEO+t+gBAAAA
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                SGVsbG8sIFRocmVlU3dpZnQhIDEyMzQ1Njc4OTA=
                """
            ),
            raw: data(
                """
                80jNycnXUQjJKEpNDS7PTCtRVDA0MjYxNTO3sDQAAA==
                """
            ),
            zlib: data(
                """
                eNrzSM3JyddRCMkoSk0NLs9MK1FUMDQyNjE1M7ewNAAAj2UIlA==
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC//NIzcnJ11EIyShKTQ0uz0wrUVQwNDI2MTUzt7A0AACMr6tDHQAAAA==
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                VGhlIHF1aWNrIGJyb3duIGZveCBqdW1wcyBvdmVyIHRoZSBsYXp5IGRvZy4=
                """
            ),
            raw: data(
                """
                C8lIVSgszUzOVkgqyi/PU0jLr1DIKs0tKFbIL0stUigBSuckVlUqpOSn6wEA
                """
            ),
            zlib: data(
                """
                eNoLyUhVKCzNTM5WSCrKL89TSMuvUMgqzS0oVsgvSy1SKAFK5yRWVSqk5KfrAQBr5BAI
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/wvJSFUoLM1MzlZIKsovz1NIy69QyCrNLShWyC9LLVIoAUrnJFZVKqTkp+sBAOklkFEsAAAA
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BB
                QkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKD
                hIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TF
                xsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w==
                """
            ),
            raw: data(
                """
                AQAB//4AAQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyAhIiMkJSYnKCkqKywtLi8wMTIzNDU2Nzg5Ojs8
                PT4/QEFCQ0RFRkdISUpLTE1OT1BRUlNUVVZXWFlaW1xdXl9gYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnd4eXp7fH1+
                f4CBgoOEhYaHiImKi4yNjo+QkZKTlJWWl5iZmpucnZ6foKGio6SlpqeoqaqrrK2ur7CxsrO0tba3uLm6u7y9vr/A
                wcLDxMXGx8jJysvMzc7P0NHS09TV1tfY2drb3N3e3+Dh4uPk5ebn6Onq6+zt7u/w8fLz9PX29/j5+vv8/f7/
                """
            ),
            zlib: data(
                """
                eNoBAAH//gABAgMEBQYHCAkKCwwNDg8QERITFBUWFxgZGhscHR4fICEiIyQlJicoKSorLC0uLzAxMjM0NTY3ODk6
                Ozw9Pj9AQUJDREVGR0hJSktMTU5PUFFSU1RVVldYWVpbXF1eX2BhYmNkZWZnaGlqa2xtbm9wcXJzdHV2d3h5ent8
                fX5/gIGCg4SFhoeIiYqLjI2Oj5CRkpOUlZaXmJmam5ydnp+goaKjpKWmp6ipqqusra6vsLGys7S1tre4ubq7vL2+
                v8DBwsPExcbHyMnKy8zNzs/Q0dLT1NXW19jZ2tvc3d7f4OHi4+Tl5ufo6err7O3u7/Dx8vP09fb3+Pn6+/z9/v+t
                9n+B
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/wEAAf/+AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEy
                MzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0
                dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2
                t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4
                +fr7/P3+/3OMBSkAAQAA
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                YWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNh
                ZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEg
                YWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNhZGFicmEgYWJyYWNh
                ZGFicmEg
                """
            ),
            raw: data(
                """
                S0wqSkxOTEkEUgqJQ5wNAA==
                """
            ),
            zlib: data(
                """
                eNpLTCpKTE5MSQRSColDnA0AahlLtQ==
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/0tMKkpMTkxJBFIKiUOcDQArTS8pzAAAAA==
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/
                AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8A/wD/AP8=
                """
            ),
            raw: data(
                """
                Y/jPMKAQAA==
                """
            ),
            zlib: data(
                """
                eNpj+M8woBAA8WE/wQ==
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/2P4zzCgEAAurrA3gAAAAA==
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                eyJuYW1lIjoiVGhyZWVTd2lmdCIsIm1vZHVsZXMiOlsiVGhyZWVNYXRoIiwiVGhyZWVDb2RlY3MiXSwicHVyZSI6
                dHJ1ZX0=
                """
            ),
            raw: data(
                """
                q1bKS8xNVbJSCskoSk0NLs9MK1HSUcrNTynNSS1WsoqGiPsmlmQAhcFs5/yU1ORipVgdpYLSIqDOkqLS1FoA
                """
            ),
            zlib: data(
                """
                eNqrVspLzE1VslIKyShKTQ0uz0wrUdJRys1PKc1JLVayioaI+yaWZACFwWzn/JTU5GKlWB2lgtIioM6SotLUWgBi
                jhhh
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/6tWykvMTVWyUgrJKEpNDS7PTCtR0lHKzU8pzUktVrKKhoj7JpZkAIXBbOf8lNTkYqVYHaWC0iKg
                zpKi0tRaAJ762mhHAAAA
                """
            ),
        ),
        RoundTrip(
            payload: data(
                """
                AwsVIS8/UWV7k63J5wwuUnigyvYpWYu/9TJsqOYrbbH3RI7aLX3PKH7WNZHvVLYfhe1cyDurIpYRiQiEB4cOkh2l
                NMBT43oTqUbggSTEaxS6ZxbCdSrclVANx4hLENKbZjMCzqF2TSYB2biZfGFIMRwJ8+TXzMO8t7SztLe8w8zX5PMJ
                HDFIYXyZuNkBJk12oc4CM2ab0hBLiMcNUJXcKnXCFme6FGvEJIHgRqkTeuNTwDSlHZIOhweECIkRliKrO8hc7YUf
                tlTvkTXWfijPfS3ajkT3sW0r5qhsMvW/i1kp9sqgeFIuDOfJrZN7ZVE/LyEVCwP49PLy9PgDCxUhLz9RZXuTrcnn
                DC5SeKDK9ilZi7/1Mmyo5ittsfdEjtotfc8oftY1ke9Uth+F7VzIO6silhGJCIQHhw6SHaU0wFPjehOpRuCBJMRr
                FLpnFsJ1KtyVUA3HiEsQ0ptmMwLOoXZNJgHZuJl8YUgxHAnz5NfMw7y3tLO0t7zDzNfk8wkcMUhhfJm42QEmTXah
                zgIzZg==
                """
            ),
            raw: data(
                """
                Y+YWVdS3D0ytnrz25HMevaCKBae+aUZ27/9qlLPimXbuxu8ufbd0a89r1F0znfg+ZJt869uYE9arlaYJdnK0sLfz
                TZJdanIg+HGV8Eq3B40qR7JFdqWLHSrVujM1gPd4h7fApdlpxkznFpb5qjHe3DGzJtHDUIbz85PrZw7v2b5l85bt
                ew6fuf7kM6eMoUdizcwdNxnVfMsWnmMyTpt9ScC74zhvwNQ7WqWHxNJ3iWQfUWl84LZSuOpx8AGTpbKT+NrZWzg6
                BacprbY+EfO2VX5byPuJptfqNM7X6t7qc/m+MVf72Yoco6/7uyM1v51aUBGkx/P85NrJ1amB9vqKotzMP758+vTl
                B/Ng9DoA
                """
            ),
            zlib: data(
                """
                eNpj5hZV1LcPTK2evPbkcx69oIoFp75pRnbv/2qUs+KZdu7G7y59t3Rrz2vUXTOd+D5km3zr25gT1quVpgl2crSw
                t/NNkl1qciD4cZXwSrcHjSpHskV2pYsdKtW6MzWA93iHt8Cl2WnGTOcWlvmqMd7cMbMm0cNQhvPzk+tnDu/ZvmXz
                lu17Dp+5/uQzp4yhR2LNzB03GdV8yxaeYzJOm31JwLvjOG/A1DtapYfE0neJZB9RaXzgtlK46nHwAZOlspP42tlb
                ODoFpymttj4R87ZVflvI+4mm1+o0ztfq3upz+b4xV/vZihyjr/u7IzW/nVpQEaTH8/zk2snVqYH2+oqi3Mw/vnz6
                9OUH82D0OgBn9r9f
                """
            ),
            gzip: data(
                """
                H4sIAAAAAAAC/2PmFlXUtw9MrZ689uRzHr2gigWnvmlGdu//apSz4pl27sbvLn23dGvPa9RdM534PmSbfOvbmBPW
                q5WmCXZytLC3802SXWpyIPhxlfBKtweNKkeyRXalix0q1bozNYD3eIe3wKXZacZM5xaW+aox3twxsybRw1CG8/OT
                62cO79m+ZfOW7XsOn7n+5DOnjKFHYs3MHTcZ1XzLFp5jMk6bfUnAu+M4b8DUO1qlh8TSd4lkH1FpfOC2UrjqcfAB
                k6Wyk/ja2Vs4OgWnKa22PhHztlV+W8j7iabX6jTO1+re6nP5vjFX+9mKHKOv+7sjNb+dWlARpMfz/OTaydWpgfb6
                iqLczD++fPr05QfzYPQ6AEfM3DyQAQAA
                """
            ),
        ),
    ]
}
