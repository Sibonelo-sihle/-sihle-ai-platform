const chatBox = document.getElementById('chat-stream-box');
const inputField = document.getElementById('user-input-field');
const transmitBtn = document.getElementById('transmit-btn');
const agentSelector = document.getElementById('agent-selector');
const fileIngestor = document.getElementById('file-ingestor');
const ingestBtn = document.getElementById('ingest-btn');
const voiceTrigger = document.getElementById('voice-trigger');

const currentSessionId = `session_${Math.random().toString(36).substring(2, 10)}`;

function parseBasicMarkdown(text) {
    let clean = text
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/```([\s\S]*?)```/g, '<pre><code>$1</code></pre>')
        .replace(/`([^`]+)`/g, '<code>$1</code>')
        .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
    return clean.replace(/\n/g, '<br>');
}

async function executeMessageTransmission(overrideText = null) {
    const rawText = overrideText || inputField.value.trim();
    if (!rawText) return;

    inputField.disabled = true;
    transmitBtn.disabled = true;

    if (!overrideText) inputField.value = '';

    appendMessageBubble(rawText, 'user');
    const indicator = appendMessageBubble('Processing structural logic pipeline...', 'assistant typing');

    try {
        const response = await fetch('/api/ai/chat', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                message: rawText,
                sessionId: currentSessionId,
                agentMode: agentSelector.value
            })
        });

        const data = await response.json();
        indicator.remove();

        if (!response.ok) {
            appendMessageBubble(`Error ${response.status}: ${data.error || 'Unable to reach AI backend.'}`, 'assistant');
            return;
        }

        appendMessageBubble(data.reply || 'No reply returned from the AI engine.', 'assistant');
    } catch (error) {
        indicator.remove();
        appendMessageBubble('Unable to establish communication with the server runtime.', 'assistant');
    } finally {
        inputField.disabled = false;
        transmitBtn.disabled = false;
        inputField.focus();
    }
}

function appendMessageBubble(text, role) {
    const bubble = document.createElement('div');
    bubble.className = `msg-bubble ${role}`;
    bubble.innerHTML = parseBasicMarkdown(text);
    chatBox.appendChild(bubble);
    chatBox.scrollTop = chatBox.scrollHeight;
    return bubble;
}

transmitBtn.addEventListener('click', () => executeMessageTransmission());
inputField.addEventListener('keydown', (e) => { if (e.key === 'Enter') executeMessageTransmission(); });
agentSelector.addEventListener('change', (e) => {
    document.getElementById('current-agent-tag').innerText = e.target.selectedOptions[0].text;
});
ingestBtn.addEventListener('click', () => fileIngestor.click());

fileIngestor.addEventListener('change', async (e) => {
    const selectedFile = e.target.files[0];
    if (!selectedFile) return;

    appendMessageBubble(`Ingesting document node: ${selectedFile.name}`, 'user');

    const formPayload = new FormData();
    formPayload.append('file', selectedFile);

    try {
        const res = await fetch('/api/tools/upload', { method: 'POST', body: formPayload });
        const data = await res.json();

        if (res.ok && data.extractedText) {
            const systemicPrompt = `Summarize and evaluate the structural information found in this ingested asset:\n\n${data.extractedText}`;
            executeMessageTransmission(systemicPrompt);
        } else {
            appendMessageBubble(data.error || 'File ingestion failed.', 'assistant');
        }
    } catch (error) {
        appendMessageBubble('Unable to upload or parse the document asset.', 'assistant');
    } finally {
        fileIngestor.value = '';
    }
});

if ('webkitSpeechRecognition' in window || 'SpeechRecognition' in window) {
    const SpeechEngine = window.SpeechRecognition || window.webkitSpeechRecognition;
    const recognizerInstance = new SpeechEngine();

    voiceTrigger.addEventListener('click', () => {
        voiceTrigger.classList.add('recording');
        recognizerInstance.start();
    });

    recognizerInstance.onresult = (event) => {
        voiceTrigger.classList.remove('recording');
        const spokenOutput = event.results[0][0].transcript;
        inputField.value = spokenOutput;
    };

    recognizerInstance.onerror = () => voiceTrigger.classList.remove('recording');
} else {
    voiceTrigger.style.display = 'none';
}