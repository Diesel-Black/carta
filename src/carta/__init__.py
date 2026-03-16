"""
CARTA - Conversation Archive for Recursive Thought Analysis.

A Python library for processing and analyzing ChatGPT conversation exports
using semantic embeddings and recursive tree structures.
"""

__version__ = "0.1.0"
__author__ = "Inside The Black Box LLC"

__all__ = ["CartaParser", "CartaEmbedder"]


def __getattr__(name):
    """Lazily import heavy modules so parser-only workflows stay lightweight."""
    if name == "CartaParser":
        from .parser.parser import CartaParser
        return CartaParser
    if name == "CartaEmbedder":
        from .embedder.embedder import CartaEmbedder
        return CartaEmbedder
    raise AttributeError(f"module {__name__!r} has no attribute {name!r}")
