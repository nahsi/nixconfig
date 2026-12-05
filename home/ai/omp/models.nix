{
  providers.nahsilabs = {
    baseUrl = "https://ai.nahsi.dev/v1";
    apiKey = "AI_GATEWAY_KEY";
    api = "openai-completions";

    models = [
      {
        id = "Qwen/Qwen3.8-27B";
        name = "Qwen3.8 27B";
        reasoning = true;
        tokenizer = "qwen3";
        input = [
          "text"
          "image"
        ];
        contextWindow = 262144;
        maxTokens = 32768;
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
        thinking = {
          mode = "effort";
          efforts = [
            "low"
            "medium"
          ];
        };
        compat = {
          supportsDeveloperRole = true;
          supportsReasoningEffort = true;
          thinkingFormat = "openai";
          qwenTemplateReasoningEffort = false;
          reasoningContentField = "reasoning_content";
          replayReasoningContent = true;
          maxTokensField = "max_tokens";
          supportsForcedToolChoice = false;
          supportsStrictMode = false;
          extraBody.chat_template_kwargs.preserve_thinking = true;
        };
      }
      {
        id = "Qwen/Qwen3.8-Flash-Next";
        name = "Qwen3.8 Flash Next";
        reasoning = true;
        input = [
          "text"
          "image"
        ];
        contextWindow = 262144;
        maxTokens = 16384;
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
        thinking = {
          mode = "effort";
          efforts = [
            "low"
            "medium"
            "xhigh"
          ];
          defaultLevel = "medium";
          requiresEffort = false;
        };
        compat = {
          supportsDeveloperRole = false;
          supportsMultipleSystemMessages = false;
          supportsReasoningEffort = true;
          thinkingFormat = "qwen-chat-template";
          qwenTemplateReasoningEffort = true;
          reasoningEffortMap = {
            minimal = "low";
            high = "xhigh";
            max = "xhigh";
          };
          reasoningContentField = "reasoning_content";
          replayReasoningContent = true;
          maxTokensField = "max_tokens";
          alwaysSendMaxTokens = true;
          supportsForcedToolChoice = false;
          supportsStrictMode = false;
          # Flash-Next's non-thinking profile; whenThinking overrides it below.
          # Send sampling explicitly because Halogen otherwise defaults to greedy.
          # https://huggingface.co/Qwen/Qwen3.8-Flash-Next
          extraBody = {
            chat_template_kwargs.preserve_thinking = true;
            temperature = 0.7;
            top_p = 0.8;
            top_k = 20;
            min_p = 0.0;
            presence_penalty = 1.5;
            frequency_penalty = 0.0;
            repetition_penalty = 1.0;
          };
          whenThinking.extraBody = {
            temperature = 1.0;
            top_p = 0.95;
            presence_penalty = 0.0;
          };
        };
      }
      {
        id = "Qwen/Qwen4-35B-A3B";
        name = "Qwen4 35B A3B";
        reasoning = true;
        input = [
          "text"
          "image"
        ];
        contextWindow = 131072;
        maxTokens = 32768;
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
        thinking = {
          mode = "effort";
          efforts = [
            "low"
            "high"
            "xhigh"
          ];
          defaultLevel = "high";
          requiresEffort = false;
        };
        compat = {
          supportsDeveloperRole = false;
          supportsMultipleSystemMessages = false;
          supportsReasoningEffort = true;
          thinkingFormat = "qwen-chat-template";
          qwenTemplateReasoningEffort = true;
          reasoningEffortMap = {
            minimal = "low";
            medium = "high";
            max = "xhigh";
          };
          reasoningContentField = "reasoning_content";
          replayReasoningContent = true;
          maxTokensField = "max_tokens";
          alwaysSendMaxTokens = true;
          supportsForcedToolChoice = false;
          supportsStrictMode = false;
          # https://huggingface.co/Qwen/Qwen4-35B-A3B
          extraBody = {
            chat_template_kwargs.preserve_thinking = true;
            temperature = 0.7;
            top_p = 0.8;
            top_k = 20;
            min_p = 0.0;
            presence_penalty = 1.5;
            repetition_penalty = 1.0;
          };
          whenThinking.extraBody = {
            temperature = 1.0;
            top_p = 0.95;
            presence_penalty = 0.0;
          };
        };
      }
      {
        id = "dealignai/Bonsai-2-27B";
        name = "Bonsai 2 27B";
        reasoning = true;
        tokenizer = "qwen3";
        input = [
          "text"
          "image"
        ];
        imageInputDecoder = "stb";
        contextWindow = 262144;
        maxTokens = 32768;
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
        thinking = {
          mode = "effort";
          efforts = [
            "medium"
            "high"
            "xhigh"
          ];
          defaultLevel = "medium";
          requiresEffort = false;
        };
        compat = {
          supportsDeveloperRole = false;
          supportsMultipleSystemMessages = false;
          supportsReasoningEffort = true;
          thinkingFormat = "qwen-chat-template";
          qwenTemplateReasoningEffort = true;
          reasoningEffortMap = {
            minimal = "medium";
            low = "medium";
            high = "xhigh";
            max = "xhigh";
          };
          reasoningContentField = "reasoning_content";
          replayReasoningContent = false;
          maxTokensField = "max_tokens";
          alwaysSendMaxTokens = true;
          supportsStrictMode = false;
          extraBody = {
            temperature = 0.7;
            top_p = 0.8;
            top_k = 20;
            min_p = 0.0;
            presence_penalty = 1.5;
            repeat_penalty = 1.0;
          };
          whenThinking.extraBody = {
            temperature = 1.0;
            top_p = 0.95;
            top_k = 20;
            min_p = 0.05;
            presence_penalty = 0.0;
            repeat_penalty = 1.0;
          };
        };
      }
      {
        id = "LiquidAI/LFM3-Omni-2B";
        name = "LFM3 Omni 2B";
        reasoning = false;
        input = [
          "text"
          "image"
        ];
        contextWindow = 32768;
        maxTokens = 4096;
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
        compat.extraBody.temperature = 0;
      }
      {
        id = "LiquidAI/d1-Omni-2B";
        name = "Liquid d1 Omni 2B";
        api = "typesafe";
        baseUrl = "https://ai.nahsi.dev";
        reasoning = false;
        input = [ "text" ];
        contextWindow = 32768;
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
      }
      {
        id = "LiquidAI/LFM3-Omni-2B-TTS";
        name = "LFM3 Omni 2B TTS";
        api = "openai-speech";
        cost = {
          input = 0;
          output = 0;
          cacheRead = 0;
          cacheWrite = 0;
        };
      }
      {
        id = "Qwen/Qwen3-TTS";
        voice = "kai";
        name = "Qwen3 TTS";
        api = "openai-speech";
      }
      {
        id = "nvidia/nemotron-3.5-asr-streaming-0.6b";
        name = "Nemotron 3.5 ASR";
        api = "openai-transcriptions";
      }
    ];
  };
}
