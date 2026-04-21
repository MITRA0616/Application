package com.palindustries.mitra.llama;

/**
 * JNI wrapper for llama.cpp
 * This class provides a Java interface to the native llama engine
 */
public class LlamaEngine {

    static {
        System.loadLibrary("llama-bridge");
    }

    /**
     * Load a llama model from the specified path
     * @param modelPath Path to the GGUF model file
     * @param nThreads Number of threads to use
     * @param nCtx Context size
     * @param nBatch Batch size
     * @param nGpuLayers Number of layers to offload to GPU (0 for CPU only)
     * @return true if model loaded successfully, false otherwise
     */
    public native boolean loadModel(
        String modelPath,
        int nThreads,
        int nCtx,
        int nBatch,
        int nGpuLayers
    );

    /**
     * Unload the currently loaded model
     */
    public native void unloadModel();

    /**
     * Generate text based on the prompt
     * @param prompt Input prompt
     * @param maxTokens Maximum number of tokens to generate
     * @param temperature Sampling temperature
     * @param topLevel Top-p sampling value
     * @return Generated text
     */
    public native String generate(
        String prompt,
        int maxTokens,
        float temperature,
        float topLevel
    );

    /**
     * Get the current context size
     * @return Context size in tokens
     */
    public native int getContextSize();

    /**
     * Reset the context (clear conversation history)
     */
    public native void resetContext();

    /**
     * Get the llama.cpp API version
     * @return Version number
     */
    public native int getVersion();

    /**
     * Tokenize a string into tokens
     * @param text Text to tokenize
     * @return Array of tokens
     */
    public native int[] tokenize(String text);

    /**
     * Decode tokens back to string
     * @param tokens Array of tokens
     * @return Decoded text
     */
    public native String decode(int[] tokens);
}
