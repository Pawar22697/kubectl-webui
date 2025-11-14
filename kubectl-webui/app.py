"""
Kubectl Web UI - Flask Application
Version: 1.0.1

🔧 Engineered by: Shubham Pawar
LinkedIn: https://www.linkedin.com/in/pawarshubham
GitHub: https://github.com/Pawar22697
"""

from flask import Flask, render_template, request, jsonify
import subprocess
import os
import logging

__version__ = '1.0.1'
__author__ = 'Shubham Pawar'
__linkedin__ = 'https://www.linkedin.com/in/pawarshubham'
__github__ = 'https://github.com/Pawar22697'

app = Flask(__name__)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

SCRIPT_PATH = "/app/scripts/kubectl-commands.sh"

BANNER = """
╔═══════════════════════════════════════════════════════════╗
║          Kubectl Web UI v1.0.1                           ║
║          🔧 Engineered by: Shubham Pawar                 ║
╚═══════════════════════════════════════════════════════════╝
"""

logger.info(BANNER)

ACTION_CATEGORIES = {
    'diagnostic': {
        'name': '🔍 Diagnostics',
        'icon': '🔍',
        'actions': {
            'diagnose-pod': {
                'name': 'Diagnose Pod',
                'description': 'Complete health check for all containers',
                'requires': ['pod_name']
            },
            'analyze-logs': {
                'name': 'Analyze Logs',
                'description': 'Smart log analysis with error detection',
                'requires': ['pod_name'],
                'optional': ['container_name']
            },
            'check-resources': {
                'name': 'Check Resources',
                'description': 'Cluster and namespace resources',
                'requires': []
            },
            'network-check': {
                'name': 'Network Check',
                'description': 'Service and pod networking',
                'requires': ['pod_name']
            },
            'validate-config': {
                'name': 'Validate Config',
                'description': 'Verify ConfigMaps and Secrets',
                'requires': ['pod_name']
            },
            'compare-pods': {
                'name': 'Compare Pods',
                'description': 'Compare two pods',
                'requires': ['pod_name', 'additional_param'],
                'labels': {'pod_name': 'Pod 1', 'additional_param': 'Pod 2'}
            }
        }
    },
    'quick_fix': {
        'name': '🛠️ Quick Fixes',
        'icon': '🛠️',
        'actions': {
            'restart-pod': {
                'name': 'Restart Pod',
                'description': 'Restart managed pod',
                'requires': ['pod_name'],
                'warning': True
            },
            'force-pull-image': {
                'name': 'Force Image Pull',
                'description': 'Recreate deployment pods',
                'requires': ['pod_name'],
                'labels': {'pod_name': 'Deployment'}
            },
            'scale-deployment': {
                'name': 'Scale Deployment',
                'description': 'Change replicas',
                'requires': ['pod_name', 'additional_param'],
                'labels': {'pod_name': 'Deployment', 'additional_param': 'Replicas'}
            },
            'cleanup-failed-pods': {
                'name': 'Cleanup Failed',
                'description': 'Remove failed pods',
                'requires': [],
                'warning': True
            }
        }
    },
    'pods': {
        'name': '📦 Pods',
        'icon': '📦',
        'actions': {
            'get-pods': {'name': 'List Pods', 'description': 'All pods', 'requires': []},
            'describe-pod': {'name': 'Describe Pod', 'description': 'Pod details', 'requires': ['pod_name']},
            'get-pod-containers': {'name': 'Pod Containers', 'description': 'List containers', 'requires': ['pod_name']},
            'get-logs': {'name': 'Get Logs', 'description': 'Container logs', 'requires': ['pod_name'], 'optional': ['container_name']},
            'get-previous-logs': {'name': 'Previous Logs', 'description': 'Crashed logs', 'requires': ['pod_name'], 'optional': ['container_name']}
        }
    },
    'workloads': {
        'name': '⚙️ Workloads',
        'icon': '⚙️',
        'actions': {
            'get-deployments': {'name': 'List Deployments', 'description': 'All deployments', 'requires': []},
            'describe-deployment': {'name': 'Describe Deploy', 'description': 'Deployment details', 'requires': ['pod_name'], 'labels': {'pod_name': 'Deployment'}},
            'get-statefulsets': {'name': 'List StatefulSets', 'description': 'All statefulsets', 'requires': []},
            'describe-statefulset': {'name': 'Describe STS', 'description': 'StatefulSet details', 'requires': ['pod_name'], 'labels': {'pod_name': 'StatefulSet'}},
            'get-daemonsets': {'name': 'List DaemonSets', 'description': 'All daemonsets', 'requires': []},
            'describe-daemonset': {'name': 'Describe DS', 'description': 'DaemonSet details', 'requires': ['pod_name'], 'labels': {'pod_name': 'DaemonSet'}}
        }
    },
    'network': {
        'name': '🌐 Network',
        'icon': '🌐',
        'actions': {
            'get-services': {'name': 'List Services', 'description': 'All services', 'requires': []},
            'describe-service': {'name': 'Describe Service', 'description': 'Service details', 'requires': ['pod_name'], 'labels': {'pod_name': 'Service'}}
        }
    },
    'cluster': {
        'name': '🖥️ Cluster',
        'icon': '🖥️',
        'actions': {
            'get-nodes': {'name': 'List Nodes', 'description': 'All nodes', 'requires': []},
            'describe-node': {'name': 'Describe Node', 'description': 'Node details', 'requires': ['pod_name'], 'labels': {'pod_name': 'Node'}},
            'get-namespaces': {'name': 'List Namespaces', 'description': 'All namespaces', 'requires': []},
            'get-events': {'name': 'Recent Events', 'description': 'Namespace events', 'requires': []}
        }
    }
}

@app.route('/')
def index():
    return render_template('index.html', action_categories=ACTION_CATEGORIES)

@app.route('/execute', methods=['POST'])
def execute_command():
    try:
        data = request.get_json()
        action = data.get('action', '')
        namespace = data.get('namespace', 'default')
        pod_name = data.get('pod_name', '')
        container_name = data.get('container_name', '')
        additional_param = data.get('additional_param', '')
        
        if not action:
            return jsonify({'success': False, 'error': 'Action required'}), 400
        
        cmd_args = [SCRIPT_PATH, action, namespace]
        if pod_name:
            cmd_args.append(pod_name)
        if additional_param:
            cmd_args.append(additional_param)
        elif container_name:
            cmd_args.append(container_name)
        
        logger.info(f"Executing: {' '.join(cmd_args)}")
        
        env = os.environ.copy()
        env['HOME'] = '/home/app'
        if 'KUBECONFIG' not in env:
            env['KUBECONFIG'] = '/home/app/.kube/config'
        
        result = subprocess.run(cmd_args, capture_output=True, text=True, timeout=60, env=env)
        
        if result.returncode == 0:
            return jsonify({'success': True, 'output': result.stdout, 'error': result.stderr if result.stderr else None})
        else:
            return jsonify({'success': False, 'output': result.stdout, 'error': result.stderr}), 500
            
    except subprocess.TimeoutExpired:
        return jsonify({'success': False, 'error': 'Command timeout (60s)'}), 500
    except Exception as e:
        logger.error(f"Error: {str(e)}")
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/health')
def health():
    return jsonify({'status': 'healthy', 'version': __version__}), 200

@app.route('/about')
def about():
    return jsonify({
        'name': 'Kubectl Web UI',
        'version': __version__,
        'author': __author__,
        'linkedin': __linkedin__,
        'github': __github__
    }), 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
