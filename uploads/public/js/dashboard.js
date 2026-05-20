document.addEventListener('DOMContentLoaded', () => {
    syncMemoryInterface();
    syncTradeDeck();
    syncLogisticsFleet();
});

const memoryList = document.getElementById('memory-list');
const memoryInput = document.getElementById('memory-input');
const saveMemoryBtn = document.getElementById('save-memory-btn');

async function syncMemoryInterface() {
    try {
        const res = await fetch('/api/memory');
        const records = await res.json();
        memoryList.innerHTML = '';

        records.forEach(item => {
            const row = document.createElement('li');
            row.className = 'dashboard-item';
            row.innerHTML = `
                <span><strong>[${item.type.toUpperCase()}]</strong> ${item.content}</span>
                <button class="btn-link" onclick="purgeMemoryNode(${item.id})">✕</button>
            `;
            memoryList.appendChild(row);
        });
    } catch (error) {
        memoryList.innerHTML = '<li class="dashboard-item">Unable to load memory nodes.</li>';
    }
}

saveMemoryBtn.addEventListener('click', async () => {
    const rawVal = memoryInput.value.trim();
    if (!rawVal) return;

    await fetch('/api/memory', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ type: 'goal', content: rawVal })
    });

    memoryInput.value = '';
    syncMemoryInterface();
});

window.purgeMemoryNode = async function(id) {
    await fetch(`/api/memory/${id}`, { method: 'DELETE' });
    syncMemoryInterface();
};

const tradeForm = document.getElementById('trade-form');
tradeForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    const currency = document.getElementById('trade-currency') ? document.getElementById('trade-currency').value : 'ZAR';
    await fetch('/api/tools/trades', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            asset: document.getElementById('trade-asset').value,
            type: document.getElementById('trade-type').value,
            risk_reward: parseFloat(document.getElementById('trade-rr').value) || 0,
            notes: `Position manually logged via execution deck. currency:${currency}`
        })
    });
    tradeForm.reset();
    syncTradeDeck();
});

async function syncTradeDeck() {
    try {
        const res = await fetch('/api/tools/trades');
        const indices = await res.json();
        const listHtml = indices.map(t => {
            // parse currency from notes if present
            let currencyLabel = 'R';
            if (t.notes && /currency:USD/.test(t.notes)) currencyLabel = '$';
            return `<div class="dashboard-item">📈 <strong>${t.asset}</strong> · ${t.type} · Target Risk: ${t.risk_reward}R · <em>${currencyLabel}</em></div>`;
        }).join('');
        document.getElementById('trade-logs').innerHTML = listHtml || '<div class="dashboard-item">No trades yet.</div>';

        // Build progress chart: trades per day
        buildProgressChart(indices.reverse());
    } catch (error) {
        document.getElementById('trade-logs').innerHTML = '<div class="dashboard-item">Unable to load trade entries.</div>';
    }
}

let progressChartInstance = null;
function buildProgressChart(trades) {
    const canvas = document.getElementById('progress-chart');
    if (!canvas) return;

    // aggregate counts by date (local date)
    const counts = {};
    trades.forEach(t => {
        const d = new Date(t.timestamp || t.created_at || Date.now());
        const key = d.toISOString().slice(0,10);
        counts[key] = (counts[key] || 0) + 1;
    });

    const labels = Object.keys(counts).sort();
    const data = labels.map(l => counts[l]);

    const ctx = canvas.getContext('2d');
    if (progressChartInstance) progressChartInstance.destroy();
    progressChartInstance = new Chart(ctx, {
        type: 'line',
        data: {
            labels,
            datasets: [{
                label: 'Trades Logged',
                data,
                backgroundColor: 'rgba(124,58,237,0.12)',
                borderColor: 'rgba(124,58,237,0.9)',
                fill: true,
                tension: 0.3,
                pointRadius: 4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
                x: { grid: { display: false }, ticks: { color: '#cbd5e1' } },
                y: { grid: { color: 'rgba(255,255,255,0.04)' }, ticks: { color: '#cbd5e1' } }
            },
            plugins: { legend: { labels: { color: '#e6eef8' } } }
        }
    });
}

const logForm = document.getElementById('logistics-form');
logForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    await fetch('/api/tools/logistics', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            route: document.getElementById('log-route').value,
            fuel_cost: parseFloat(document.getElementById('log-fuel').value) || 0,
            efficiency: parseFloat(document.getElementById('log-eff').value) || 0,
            notes: 'Committed via manual network override update.'
        })
    });
    logForm.reset();
    syncLogisticsFleet();
});

async function syncLogisticsFleet() {
    try {
        const res = await fetch('/api/tools/logistics');
        const nodes = await res.json();
        document.getElementById('logistics-logs').innerHTML = nodes.map(l => 
            `<div class="dashboard-item">🚚 <strong>${l.route}</strong> · Fuel: $${l.fuel_cost} · Eff: ${l.efficiency}</div>`
        ).join('');
    } catch (error) {
        document.getElementById('logistics-logs').innerHTML = '<div class="dashboard-item">Unable to load logistics entries.</div>';
    }
}